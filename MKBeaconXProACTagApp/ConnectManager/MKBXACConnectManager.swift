import Foundation
@preconcurrency import CoreBluetooth

private final class MKBXACConnectResult: @unchecked Sendable {
    private let lock = NSLock()
    private var storedValue: [String: Any] = [:]

    var value: [String: Any] {
        get {
            lock.lock()
            defer { lock.unlock() }
            return storedValue
        }
        set {
            lock.lock()
            storedValue = newValue
            lock.unlock()
        }
    }
}

public final class MKBXACConnectManager: @unchecked Sendable {
    public static let shared = MKBXACConnectManager()

    public var password = ""
    public var needPassword = false
    /// 当前连接的设备是不是Quuppa设备
    public var isQuuppa = false

    public var axisType = 0
    public var temperatureType = 0
    public var lightSensorType = 0
    public var pirSensorType = 0
    public var tofSensorType = 0

    private let connectQueue = DispatchQueue(label: "com.moko.connectQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    private init() {}

    public func connectDevice(peripheral: CBPeripheral,
                              password: String,
                              sucBlock: (() -> Void)?,
                              failedBlock: @escaping @Sendable (Error) -> Void) {
        connectQueue.async { [weak self] in
            guard let self else { return }
            let result: [String: Any]
            if !password.isEmpty, password.utf16.count <= 16 {
                //有密码登录
                result = self.connect(peripheral: peripheral, password: password)
                self.needPassword = true
                self.password = password
            } else {
                //免密登录
                result = self.connect(peripheral: peripheral)
                self.needPassword = false
                self.password = ""
            }

            guard result["success"] as? Bool == true else {
                self.operationFailedMsg(result["msg"] as? String ?? "", completeBlock: failedBlock)
                return
            }
            guard self.readSoftware() else {
                self.operationFailedMsg("Read Software Error", completeBlock: failedBlock)
                return
            }
            guard self.readSensorType() else {
                self.operationFailedMsg("Read Sensor Type Error", completeBlock: failedBlock)
                return
            }
            self.runOnMain {
                sucBlock?()
            }
        }
    }

    // MARK: - interface

    private func connect(peripheral: CBPeripheral, password: String) -> [String: Any] {
        let connectResult = MKBXACConnectResult()
        MKBXACCentralManager.shared.connect(peripheral: peripheral, password: password, sucBlock: { _ in
            connectResult.value = ["success": true]
            self.semaphore.signal()
        }, failedBlock: { error in
            connectResult.value = [
                "success": false,
                "msg": (error as NSError).userInfo["errorInfo"] as? String ?? ""
            ]
            self.semaphore.signal()
        })
        semaphore.wait()
        return connectResult.value
    }

    private func connect(peripheral: CBPeripheral) -> [String: Any] {
        let connectResult = MKBXACConnectResult()
        MKBXACCentralManager.shared.connect(peripheral: peripheral, sucBlock: { _ in
            connectResult.value = ["success": true]
            self.semaphore.signal()
        }, failedBlock: { error in
            connectResult.value = [
                "success": false,
                "msg": (error as NSError).userInfo["errorInfo"] as? String ?? ""
            ]
            self.semaphore.signal()
        })
        semaphore.wait()
        return connectResult.value
    }

    private func readSensorType() -> Bool {
        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_readSensorType(sucBlock: { returnData in
            successBox.value = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.axisType = (result?["axisType"] as? String).flatMap(Int.init) ?? 0
            self.temperatureType = (result?["temperatureType"] as? String).flatMap(Int.init) ?? 0
            self.lightSensorType = (result?["lightSensorType"] as? String).flatMap(Int.init) ?? 0
            self.pirSensorType = (result?["pirSensorType"] as? String).flatMap(Int.init) ?? 0
            self.tofSensorType = (result?["tofSensorType"] as? String).flatMap(Int.init) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    private func readSoftware() -> Bool {
        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_readSoftware(sucBlock: { returnData in
            successBox.value = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let software = result?["software"] as? String ?? ""
            self.isQuuppa = software == "BXP-A-QH"
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    // MARK: - private method

    private func operationFailedMsg(_ msg: String, completeBlock: @escaping (Error) -> Void) {
        runOnMain {
            MKBXACCentralManager.shared.disconnect()
            let error = NSError(
                domain: "connectDevice",
                code: -999,
                userInfo: ["errorInfo": msg]
            )
            completeBlock(error)
        }
    }

    private func runOnMain(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }
}
