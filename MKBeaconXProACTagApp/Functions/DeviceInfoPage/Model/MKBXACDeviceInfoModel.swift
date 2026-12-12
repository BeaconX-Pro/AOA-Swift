import Foundation

final class MKBXACDeviceInfoModel: @unchecked Sendable {
    /// 软件版本
    var software = ""
    /// 固件版本
    var firmware = ""
    /// 硬件版本
    var hardware = ""
    /// 电压
    var voltage = ""
    /// mac地址
    var macAddress = ""
    /// 产品型号
    var productMode = ""
    /// 厂商信息
    var manu = ""
    /// 生产日期
    var manuDate = ""

    private let readQueue = DispatchQueue(label: "deviceInfoParamsQueue")
    private let semaphore = DispatchSemaphore(value: 0)

    /// 开始读取设备信息
    func readData(sucBlock: @escaping () -> Void,
                  failedBlock: @escaping (Error) -> Void) {
        readQueue.async { [weak self] in
            guard let self else { return }
            if !self.readMacAddress() {
                self.operationFailedBlockWithMsg("Read mac address error", block: failedBlock)
                return
            }
            if !self.readBatteryVoltage() {
                self.operationFailedBlockWithMsg("Read battery voltage error", block: failedBlock)
                return
            }
            if !self.readDeviceModel() {
                self.operationFailedBlockWithMsg("Read device model error", block: failedBlock)
                return
            }
            if !self.readSoftware() {
                self.operationFailedBlockWithMsg("Read software error", block: failedBlock)
                return
            }
            if !self.readHardware() {
                self.operationFailedBlockWithMsg("Read hardware error", block: failedBlock)
                return
            }
            if !self.readFirmware() {
                self.operationFailedBlockWithMsg("Read firmware error", block: failedBlock)
                return
            }
            if !self.readManu() {
                self.operationFailedBlockWithMsg("Read manu error", block: failedBlock)
                return
            }
            if !self.readManuDate() {
                self.operationFailedBlockWithMsg("Read manu date error", block: failedBlock)
                return
            }
            self.runOnMain {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readMacAddress() -> Bool {
        let (success, result) = read { suc, failed in
            MKBXACInterface.bxa_readMacAddress(sucBlock: suc, failedBlock: failed)
        }
        macAddress = result["macAddress"] as? String ?? ""
        return success
    }

    private func readBatteryVoltage() -> Bool {
        let (success, result) = read { suc, failed in
            MKBXACInterface.bxa_readBatteryVoltage(sucBlock: suc, failedBlock: failed)
        }
        voltage = result["voltage"] as? String ?? ""
        return success
    }

    private func readDeviceModel() -> Bool {
        let (success, result) = read { suc, failed in
            MKBXACInterface.bxa_readDeviceModel(sucBlock: suc, failedBlock: failed)
        }
        productMode = result["modeID"] as? String ?? ""
        return success
    }

    private func readSoftware() -> Bool {
        let (success, result) = read { suc, failed in
            MKBXACInterface.bxa_readSoftware(sucBlock: suc, failedBlock: failed)
        }
        software = result["software"] as? String ?? ""
        return success
    }

    private func readFirmware() -> Bool {
        let (success, result) = read { suc, failed in
            MKBXACInterface.bxa_readFirmware(sucBlock: suc, failedBlock: failed)
        }
        firmware = result["firmware"] as? String ?? ""
        return success
    }

    private func readHardware() -> Bool {
        let (success, result) = read { suc, failed in
            MKBXACInterface.bxa_readHardware(sucBlock: suc, failedBlock: failed)
        }
        hardware = result["hardware"] as? String ?? ""
        return success
    }

    private func readManu() -> Bool {
        let (success, result) = read { suc, failed in
            MKBXACInterface.bxa_readManufacturer(sucBlock: suc, failedBlock: failed)
        }
        manu = result["manufacturer"] as? String ?? ""
        return success
    }

    private func readManuDate() -> Bool {
        let (success, result) = read { suc, failed in
            MKBXACInterface.bxa_readProductionDate(sucBlock: suc, failedBlock: failed)
        }
        manuDate = result["productionDate"] as? String ?? ""
        return success
    }

    // MARK: - Private

    private func read(
        _ block: (@escaping (Any) -> Void, @escaping (Error) -> Void) -> Void
    ) -> (Bool, [String: Any]) {
        let successBox = MKBXACBoolBox()
        let resultBox = MKBXACResultBox()
        block({ returnData in
            successBox.value = true
            resultBox.value = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.semaphore.signal()
        }, { _ in
            self.semaphore.signal()
        })
        semaphore.wait()
        return (successBox.value, resultBox.value)
    }

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (Error) -> Void) {
        runOnMain {
            let error = NSError(
                domain: "deviceInformation",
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
