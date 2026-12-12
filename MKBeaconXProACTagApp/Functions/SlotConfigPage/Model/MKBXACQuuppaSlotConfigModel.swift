import Foundation

final class MKBXACQuuppaSlotConfigModel: @unchecked Sendable {
    /*
     0: 10ms
     1: 20ms
     2: 50ms
     3: 100ms
     4: 200ms
     5: 250ms
     6: 333ms
     7: 500ms
     8: 1000ms
     9: 2000ms
     10: 5000ms
     11: 10000ms
     12: 20000ms
     13: 50000ms
     */
    var advInterval1 = 0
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
    var advTxPower1 = 0
    /*
     0: 10ms
     1: 20ms
     2: 50ms
     3: 100ms
     4: 200ms
     5: 250ms
     6: 333ms
     7: 500ms
     8: 1000ms
     9: 2000ms
     10: 5000ms
     11: 10000ms
     12: 20000ms
     13: 50000ms
     */
    var advInterval2 = 0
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
    var advTxPower2 = 0

    private let readQueue = DispatchQueue(label: "ADVERTISEMENTQueue")
    private let semaphore = DispatchSemaphore(value: 0)
    private let intervalList = ["10", "20", "50", "100", "200", "250", "333", "500",
                                "1000", "2000", "5000", "10000", "20000", "50000"]

    func readData(sucBlock: @escaping () -> Void,
                  failedBlock: @escaping (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self else { return }
            if !self.readAdvParams(0) {
                self.operationFailedBlockWithMsg("Read Adv Parmas1 Error", block: failedBlock)
                return
            }
            if !self.readAdvParams(1) {
                self.operationFailedBlockWithMsg("Read Adv Parmas2 Error", block: failedBlock)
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
            if !self.configAdvParams(0) {
                self.operationFailedBlockWithMsg("Config Adv Params1 Error", block: failedBlock)
                return
            }
            if !self.configAdvParams(1) {
                self.operationFailedBlockWithMsg("Config Adv Params2 Error", block: failedBlock)
                return
            }
            self.runOnMain {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readAdvParams(_ slotIndex: Int) -> Bool {
        guard let slotType = MKBXACQuuppaSlotType(rawValue: slotIndex) else { return false }
        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_readQuuppaAdvModeParam(slotIndex: slotType, sucBlock: { returnData in
            successBox.value = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let advInterval = self.parseAdvInterval(Self.intValue(result?["advInteravl"]))
            let advTxPower = Self.intValue(result?["txPower"])

            if slotIndex == 0 {
                self.advInterval1 = advInterval
                self.advTxPower1 = advTxPower
            } else {
                self.advInterval2 = advInterval
                self.advTxPower2 = advTxPower
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    private func configAdvParams(_ slotIndex: Int) -> Bool {
        guard let slotType = MKBXACQuuppaSlotType(rawValue: slotIndex) else { return false }
        let power = MKBXACTxPower(rawValue: slotIndex == 0 ? advTxPower1 : advTxPower2) ?? .neg40dBm
        let advInterval = slotIndex == 0 ? advInterval1 : advInterval2

        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_configQuuppaAdvModeParam(
            slotType: slotType,
            advInterval: Int(intervalList[advInterval]) ?? 0,
            txPower: power,
            sucBlock: {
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
     6: 333ms
     7: 500ms
     8: 1000ms
     9: 2000ms
     10: 5000ms
     11: 10000ms
     12: 20000ms
     13: 50000ms
     */
    private func parseAdvInterval(_ interval: Int) -> Int {
        switch interval {
        case 10: return 0
        case 20: return 1
        case 50: return 2
        case 100: return 3
        case 200: return 4
        case 250: return 5
        case 333: return 6
        case 500: return 7
        case 1000: return 8
        case 2000: return 9
        case 5000: return 10
        case 10000: return 11
        case 20000: return 12
        case 50000: return 13
        default: return 0
        }
    }

    private static func intValue(_ value: Any?) -> Int {
        if let value = value as? NSNumber { return value.intValue }
        if let value = value as? String { return Int(value) ?? 0 }
        return 0
    }

    private func runOnMain(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }
}
