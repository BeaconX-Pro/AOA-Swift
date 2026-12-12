import Foundation

final class MKBXACPowerConfigModel: @unchecked Sendable {
    var isOn = false
    var time = ""

    private let readQueue = DispatchQueue(label: "accelerationQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    func readData(sucBlock: @escaping () -> Void,
                  failedBlock: @escaping (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self else { return }
            if !self.readStaticTriggerTimeParams() {
                self.operationFailedBlockWithMsg("Read Params Error", block: failedBlock)
                return
            }
            self.runOnMain {
                sucBlock()
            }
        }
    }

    func configData(sucBlock: @escaping () -> Void,
                    failedBlock: @escaping (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self else { return }
            if !self.validParams() {
                self.operationFailedBlockWithMsg("Params Error", block: failedBlock)
                return
            }
            if !self.configStaticTriggerTimeParams() {
                self.operationFailedBlockWithMsg("Config Params Error", block: failedBlock)
                return
            }
            self.runOnMain {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readStaticTriggerTimeParams() -> Bool {
        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_readStaticTriggerTime(sucBlock: { returnData in
            successBox.value = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let time = (result?["time"] as? String).flatMap(Int.init) ?? 0
            if time == 0 {
                self.isOn = false
            } else {
                self.isOn = true
                self.time = result?["time"] as? String ?? ""
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    private func configStaticTriggerTimeParams() -> Bool {
        let successBox = MKBXACBoolBox()
        var time = 0
        if isOn {
            time = Int(self.time) ?? 0
        }
        MKBXACInterface.bxa_configStaticTriggerTime(time, sucBlock: {
            successBox.value = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    // MARK: - private method

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (Error) -> Void) {
        runOnMain {
            let error = NSError(
                domain: "acceleration",
                code: -999,
                userInfo: ["errorInfo": msg]
            )
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !isOn { return true }
        guard !time.isEmpty, let value = Int(time), value >= 1, value <= 65535 else { return false }
        return true
    }

    private func runOnMain(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }
}
