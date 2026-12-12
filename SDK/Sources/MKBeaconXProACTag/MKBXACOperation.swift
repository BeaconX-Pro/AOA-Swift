import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public typealias MKBXACOperationCompleteBlock = (Error?, Any?) -> Void

public final class MKBXACOperation: Operation, MKSwiftBleOperationProtocol, @unchecked Sendable {
    public let operationID: MKBXACOperationID

    private let commandBlock: () -> Void
    private let completeBlock: MKBXACOperationCompleteBlock
    private var receiveTimer: DispatchSourceTimer?
    private var timeout = false
    private var receiveTimerCount = 0

    private let lock = NSLock()
    private var _executing = false
    private var _finished = false

    public init(operationID: MKBXACOperationID,
                commandBlock: @escaping () -> Void,
                completeBlock: @escaping MKBXACOperationCompleteBlock) {
        self.operationID = operationID
        self.commandBlock = commandBlock
        self.completeBlock = completeBlock
        super.init()
    }

    deinit {
        receiveTimer?.cancel()
    }

    public override var isAsynchronous: Bool { true }

    public override var isExecuting: Bool {
        lock.lock()
        defer { lock.unlock() }
        return _executing
    }

    public override var isFinished: Bool {
        lock.lock()
        defer { lock.unlock() }
        return _finished
    }

    public override func start() {
        if isFinished || isCancelled {
            willChangeValue(forKey: "isFinished")
            lock.lock()
            _finished = true
            lock.unlock()
            didChangeValue(forKey: "isFinished")
            return
        }
        willChangeValue(forKey: "isExecuting")
        lock.lock()
        _executing = true
        lock.unlock()
        didChangeValue(forKey: "isExecuting")
        startCommunication()
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateValueFor characteristic: CBCharacteristic) {
        dataParserReceivedData(MKBXACTaskAdopter.parseReadDataWithCharacteristic(characteristic))
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didWriteValueFor characteristic: CBCharacteristic) {
        dataParserReceivedData(MKBXACTaskAdopter.parseWriteDataWithCharacteristic(characteristic))
    }

    private func startCommunication() {
        if isCancelled { return }
        commandBlock()
        startReceiveTimer()
    }

    private func startReceiveTimer() {
        let timer = DispatchSource.makeTimerSource(queue: DispatchQueue.global(qos: .default))
        timer.schedule(deadline: .now(), repeating: 0.1)
        timer.setEventHandler { [weak self] in
            guard let self else { return }
            if self.timeout || self.receiveTimerCount >= 50 {
                //接受数据超时
                self.receiveTimerCount = 0
                self.communicationTimeout()
                return
            }
            self.receiveTimerCount += 1
        }
        receiveTimer = timer
        if isCancelled { return }
        timer.resume()
    }

    private func cancelTimer() {
        receiveTimer?.cancel()
        receiveTimer = nil
    }

    private func finishOperation() {
        lock.lock()
        if _finished {
            lock.unlock()
            return
        }
        lock.unlock()

        willChangeValue(forKey: "isExecuting")
        lock.lock()
        _executing = false
        lock.unlock()
        didChangeValue(forKey: "isExecuting")

        willChangeValue(forKey: "isFinished")
        lock.lock()
        _finished = true
        lock.unlock()
        didChangeValue(forKey: "isFinished")
    }

    private func communicationTimeout() {
        timeout = true
        cancelTimer()
        finishOperation()
        let error = NSError(
            domain: "com.moko.operationError",
            code: -999,
            userInfo: ["errorInfo": "Communication timeout"]
        )
        completeBlock(error, nil)
    }

    private func dataParserReceivedData(_ dataDic: [String: Any]) {
        guard !isCancelled, isExecuting, MKValidator.isValidDictionary(dataDic), !timeout else { return }
        guard let rawValue = dataDic["operationID"] as? Int,
              let operationID = MKBXACOperationID(rawValue: rawValue),
              operationID != .defaultTask,
              operationID == self.operationID else { return }
        guard let returnData = dataDic["returnData"] as? [String: Any],
              MKValidator.isValidDictionary(returnData) else { return }

        cancelTimer()
        finishOperation()
        completeBlock(nil, returnData)
    }
}
