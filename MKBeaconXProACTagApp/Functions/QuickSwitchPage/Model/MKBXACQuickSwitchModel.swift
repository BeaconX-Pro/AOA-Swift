import Foundation

final class MKBXACQuickSwitchModel: @unchecked Sendable {
    var passwordVerification = false
    /// BXP-A-C
    var trigger = false
    /// Quuppa
    var turnOffByButton = false
    /// Quuppa
    var resetByButton = false
    /// Quuppa
    var buttonTriggerAdv = false

    private let readQueue = DispatchQueue(label: "quickSwitchQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    func read(sucBlock: @escaping () -> Void,
              failedBlock: @escaping (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self else { return }
            if !self.readPasswordVerification() {
                self.operationFailedBlockWithMsg("Read Password verification Error", block: failedBlock)
                return
            }

            if MKBXACConnectManager.shared.isQuuppa {
                //Quupa
                if !self.readTurnOffByButton() {
                    self.operationFailedBlockWithMsg("Read Turn Off By Button Error", block: failedBlock)
                    return
                }
                if !self.readResetByButton() {
                    self.operationFailedBlockWithMsg("Read Reset By Button Error", block: failedBlock)
                    return
                }
                if !self.readNFCButtonTriggerADV() {
                    self.operationFailedBlockWithMsg("Read NFC/Button Trigger ADV Error", block: failedBlock)
                    return
                }
            } else {
                //BXP-A-C
                if !self.readTriggerLEDIndicator() {
                    self.operationFailedBlockWithMsg("Read Trigger LED indicator Error", block: failedBlock)
                    return
                }
            }

            self.runOnMain {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readTriggerLEDIndicator() -> Bool {
        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_readTriggerLEDIndicatorStatus(sucBlock: { returnData in
            successBox.value = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.trigger = Self.boolValue(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    private func readPasswordVerification() -> Bool {
        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_readPasswordVerification(sucBlock: { returnData in
            successBox.value = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.passwordVerification = Self.boolValue(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    private func readTurnOffByButton() -> Bool {
        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_readTurnOffByButtonStatus(sucBlock: { returnData in
            successBox.value = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.turnOffByButton = Self.boolValue(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    private func readResetByButton() -> Bool {
        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_readResetByButtonStatus(sucBlock: { returnData in
            successBox.value = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.resetByButton = Self.boolValue(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    private func readNFCButtonTriggerADV() -> Bool {
        let successBox = MKBXACBoolBox()
        MKBXACInterface.bxa_readNFCButtonTriggerADVStatus(sucBlock: { returnData in
            successBox.value = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.buttonTriggerAdv = Self.boolValue(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return successBox.value
    }

    // MARK: - private method

    private static func boolValue(_ value: Any?) -> Bool {
        if let value = value as? Bool { return value }
        if let value = value as? NSNumber { return value.boolValue }
        return false
    }

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (Error) -> Void) {
        runOnMain {
            let error = NSError(
                domain: "quickSwitchParams",
                code: -999,
                userInfo: ["errorInfo": msg]
            )
            block(error)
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
