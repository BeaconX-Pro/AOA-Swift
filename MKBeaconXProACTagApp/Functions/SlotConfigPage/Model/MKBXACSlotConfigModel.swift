import Foundation

private final class MKBXACNormalAdvModel: NSObject, MKBXACNormalAdvModeParamProtocol {
    /// Device advertising interval.0ms ~ 65535ms.
    var advInterval = 0
    /// Device broadcast power.
    var txPower: MKBXACTxPower = .neg40dBm
    /// Device broadcast duration.1s ~ 65535s.
    var advDuration = 0
    /// Device standby time.0s ~ 65535s.
    var standbyDuration = 0
    /// Broadcast channel frequency.
    var advChannel: MKBXACAdvChannel = .mhz2401
}

private final class MKBXACButtonTriggerAdvModel: NSObject, MKBXACButtonTriggerAdvModeParamProtocol {
    /// Device advertising interval.0ms ~ 65535ms.
    var advInterval = 0
    /// Device broadcast power.
    var txPower: MKBXACTxPower = .neg40dBm
    /// Device broadcast duration.1s ~ 65535s.
    var advDuration = 0
    /// Trigger Type.
    var triggerType: MKBXACButtonTriggerType = .noTrigger
}

final class MKBXACSlotConfigModel: @unchecked Sendable {
    /*
     0:2401MHZ
     1:2402MHZ
     2:2426MHZ
     3:2480MHZ
     4:2481MHZ
     */
    var advChannel = 0
    /*
     0: 10ms
     1: 20ms
     2: 50ms
     3: 100ms
     4: 200ms
     5: 250ms
     6: 500ms
     7: 1000ms
     8: 2000ms
     9: 5000ms
     10: 10000ms
     11: 20000ms
     12: 50000ms
     */
    var advInterval = 0
    var advDuration = ""
    var standbyDuration = ""
    /*
     0:-40dBm
     1:-30dBm
     2:-20dBm
     3:-16dBm
     4:-12dBm
     5:-8dBm
     6:-4dBm
     7:0dBm
     8:3dBm
     9:4dBm
     */
    var advTxPower = 0

    var trigger = false
    /// 0:Single click button   1:Press button twice  2:Press button three times
    var triggerType = 0
    /*
     0: 10ms
     1: 20ms
     2: 50ms
     3: 100ms
     4: 200ms
     5: 250ms
     6: 500ms
     7: 1000ms
     8: 2000ms
     9: 5000ms
     10: 10000ms
     11: 20000ms
     12: 50000ms
     */
    var triggerInterval = 0
    var triggerDuration = ""
    /*
     0:-40dBm
     1:-30dBm
     2:-20dBm
     3:-16dBm
     4:-12dBm
     5:-8dBm
     6:-4dBm
     7:0dBm
     8:3dBm
     9:4dBm
     */
    var triggerTxPower = 0

    private let readQueue = DispatchQueue(label: "ADVERTISEMENTQueue")
    private let semaphore = DispatchSemaphore(value: 0)
    private let intervalList = ["10", "20", "50", "100", "200", "250", "500",
                                "1000", "2000", "5000", "10000", "20000", "50000"]

    func readData(sucBlock: @escaping () -> Void,
                  failedBlock: @escaping (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self else { return }
            if !self.readAdvParams() {
                self.operationFailedBlockWithMsg("Read Adv Parmas Error", block: failedBlock)
                return
            }
            if !self.readTriggerParams() {
                self.operationFailedBlockWithMsg("Read Trigger Params Error", block: failedBlock)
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
            if !self.configAdvParams() {
                self.operationFailedBlockWithMsg("Config Adv Params Error", block: failedBlock)
                return
            }
            if !self.configTriggerParams() {
                self.operationFailedBlockWithMsg("Config Trigger Params Error", block: failedBlock)
                return
            }
            self.runOnMain {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readAdvParams() -> Bool {
        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_readNormalAdvModeParam(sucBlock: { returnData in
            successBox.value = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.advInterval = self.parseAdvInterval(Self.intValue(result?["advInteravl"]))
            self.advTxPower = Self.intValue(result?["txPower"])
            self.advDuration = Self.stringValue(result?["advDuration"])
            self.advChannel = Self.intValue(result?["advChannel"])
            self.standbyDuration = Self.stringValue(result?["standbyDuration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    private func configAdvParams() -> Bool {
        let model = MKBXACNormalAdvModel()
        model.advInterval = Int(intervalList[advInterval]) ?? 0
        model.txPower = MKBXACTxPower(rawValue: advTxPower) ?? .neg40dBm
        model.advDuration = Int(advDuration) ?? 0
        model.standbyDuration = Int(standbyDuration) ?? 0
        model.advChannel = MKBXACAdvChannel(rawValue: advChannel) ?? .mhz2401

        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_configNormalAdvModeParam(model, sucBlock: {
            successBox.value = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    private func readTriggerParams() -> Bool {
        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_readButtonTriggerAdvModeParam(sucBlock: { returnData in
            successBox.value = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.triggerInterval = self.parseAdvInterval(Self.intValue(result?["advInteravl"]))
            self.triggerTxPower = Self.intValue(result?["txPower"])
            self.triggerDuration = Self.stringValue(result?["advDuration"])
            let triggerType = Self.intValue(result?["triggerTrigger"])
            if triggerType == 0 {
                //无触发
                self.trigger = false
            } else {
                //出发
                self.trigger = true
                self.triggerType = triggerType - 1
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    private func configTriggerParams() -> Bool {
        let model = MKBXACButtonTriggerAdvModel()
        model.advInterval = Int(intervalList[triggerInterval]) ?? 0
        model.txPower = MKBXACTxPower(rawValue: triggerTxPower) ?? .neg40dBm
        model.advDuration = Int(triggerDuration) ?? 0
        if !trigger {
            model.triggerType = .noTrigger
        } else {
            model.triggerType = MKBXACButtonTriggerType(rawValue: triggerType + 1) ?? .noTrigger
        }

        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_configButtonTriggerAdvModeParam(model, sucBlock: {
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
                domain: "ADVERTISEMENT",
                code: -999,
                userInfo: ["errorInfo": msg]
            )
            block(error)
        }
    }

    /*
     0: 10ms
     1: 20ms
     2: 50ms
     3: 100ms
     4: 200ms
     5: 250ms
     6: 500ms
     7: 1000ms
     8: 2000ms
     9: 5000ms
     10: 10000ms
     11: 20000ms
     12: 50000ms
     */
    private func parseAdvInterval(_ interval: Int) -> Int {
        switch interval {
        case 10: return 0
        case 20: return 1
        case 50: return 2
        case 100: return 3
        case 200: return 4
        case 250: return 5
        case 500: return 6
        case 1000: return 7
        case 2000: return 8
        case 5000: return 9
        case 10000: return 10
        case 20000: return 11
        case 50000: return 12
        default: return 0
        }
    }

    private func validParams() -> Bool {
        guard !advDuration.isEmpty, let adv = Int(advDuration), adv >= 1, adv <= 65535 else {
            return false
        }
        guard !standbyDuration.isEmpty, let standby = Int(standbyDuration), standby >= 0, standby <= 65535 else {
            return false
        }
        guard !triggerDuration.isEmpty, let trigger = Int(triggerDuration), trigger >= 0, trigger <= 65535 else {
            return false
        }
        return true
    }

    private static func intValue(_ value: Any?) -> Int {
        if let value = value as? NSNumber { return value.intValue }
        if let value = value as? String { return Int(value) ?? 0 }
        return 0
    }

    private static func stringValue(_ value: Any?) -> String {
        if let value = value as? String { return value }
        if let value = value as? NSNumber { return value.stringValue }
        return ""
    }

    private func runOnMain(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }
}
