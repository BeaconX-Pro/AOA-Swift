import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public enum MKBXACInterface {

    // MARK: - Device Information

    /// Read product model
    public static func bxa_readDeviceModel(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXACCentralManager.shared.peripheral()?.bxa_deviceModel else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXACCentralManager.shared.addReadTask(taskID: .readDeviceModel,
                                                characteristic: characteristic,
                                                successBlock: sucBlock,
                                                failureBlock: failedBlock)
    }

    /// Reading the production date of device
    public static func bxa_readProductionDate(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXACCentralManager.shared.peripheral()?.bxa_productDate else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXACCentralManager.shared.addReadTask(taskID: .readProductDate,
                                                characteristic: characteristic,
                                                successBlock: sucBlock,
                                                failureBlock: failedBlock)
    }

    /// Read device firmware information
    public static func bxa_readFirmware(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXACCentralManager.shared.peripheral()?.bxa_firmware else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXACCentralManager.shared.addReadTask(taskID: .readFirmware,
                                                characteristic: characteristic,
                                                successBlock: sucBlock,
                                                failureBlock: failedBlock)
    }

    /// Read device hardware information
    public static func bxa_readHardware(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXACCentralManager.shared.peripheral()?.bxa_hardware else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXACCentralManager.shared.addReadTask(taskID: .readHardware,
                                                characteristic: characteristic,
                                                successBlock: sucBlock,
                                                failureBlock: failedBlock)
    }

    /// Read device software information
    public static func bxa_readSoftware(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXACCentralManager.shared.peripheral()?.bxa_software else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXACCentralManager.shared.addReadTask(taskID: .readSoftware,
                                                characteristic: characteristic,
                                                successBlock: sucBlock,
                                                failureBlock: failedBlock)
    }

    /// Read device manufacturer information
    public static func bxa_readManufacturer(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXACCentralManager.shared.peripheral()?.bxa_manufacturer else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXACCentralManager.shared.addReadTask(taskID: .readManufacturer,
                                                characteristic: characteristic,
                                                successBlock: sucBlock,
                                                failureBlock: failedBlock)
    }

    // MARK: - Custom

    /// Read the mac address of the device.
    /// @{ @"macAddress":@"AA:BB:CC:DD:EE:FF" }
    public static func bxa_readMacAddress(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readMacAddress,
                 cmdFlag: "20",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the sampling rate, scale and sensitivity of the 3-axis accelerometer sensor
    public static func bxa_readThreeAxisDataParams(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readThreeAxisDataParams,
                 cmdFlag: "21",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Turn off Beacon by button status.(Only for Quupaa)
    public static func bxa_readTurnOffByButtonStatus(sucBlock: @escaping (Any) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readTurnOffByButtonStatus,
                 cmdFlag: "29",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the trigger LED indicator light reminder status.
    public static func bxa_readTriggerLEDIndicatorStatus(sucBlock: @escaping (Any) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readTriggerLEDIndicatorStatus,
                 cmdFlag: "30",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Voltage of the device.
    public static func bxa_readBatteryVoltage(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readBatteryVoltage,
                 cmdFlag: "31",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Normal Broadcast Mode Parameters.
    public static func bxa_readNormalAdvModeParam(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readNormalAdvModeParam,
                 cmdFlag: "35",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Button trigger broadcast mode parameters.
    public static func bxa_readButtonTriggerAdvModeParam(sucBlock: @escaping (Any) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readButtonTriggerAdvModeParam,
                 cmdFlag: "36",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Static trigger time.
    public static func bxa_readStaticTriggerTime(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readStaticTriggerTime,
                 cmdFlag: "37",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Reset Beacon by button status.(Only for Quupaa)
    public static func bxa_readResetByButtonStatus(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readResetByButtonStatus,
                 cmdFlag: "38",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read device sensor type.
    public static func bxa_readSensorType(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readSensorType,
                 cmdFlag: "39",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read NFC/Button Trigger ADV status.(Only for Quupaa)
    public static func bxa_readNFCButtonTriggerADVStatus(sucBlock: @escaping (Any) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(taskID: .readNFCButtonTriggerADVStatus,
                 cmdFlag: "3f",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Quuppa Broadcast Mode Parameters.(Only for Quupaa)
    public static func bxa_readQuuppaAdvModeParam(slotIndex: MKBXACQuuppaSlotType,
                                                  sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = "ea004101"
            + MKSwiftBleSDKAdopter.fetchHexValue(UInt(slotIndex.rawValue), byteLen: 1)
        guard let characteristic = MKBXACCentralManager.shared.peripheral()?.bxa_custom else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXACCentralManager.shared.addTask(taskID: .readQuuppaAdvModeParam,
                                            characteristic: characteristic,
                                            commandData: commandString,
                                            successBlock: sucBlock,
                                            failureBlock: failedBlock)
    }

    // MARK: - AA07 密码相关

    /// Whether the device has enabled password verification when connecting.
    public static func bxa_readPasswordVerification(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readPasswordData(taskID: .readNeedPassword,
                         cmdFlag: "53",
                         sucBlock: { returnData in
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let isOn = (result?["state"] as? String) == "01"
            let dic: [String: Any] = [
                "msg": "success",
                "code": "1",
                "result": ["isOn": isOn]
            ]
            sucBlock(dic)
        }, failedBlock: failedBlock)
    }

    // MARK: - Private

    private static func readData(taskID: MKBXACOperationID,
                                 cmdFlag flag: String,
                                 sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ea00" + flag + "00"
        guard let characteristic = MKBXACCentralManager.shared.peripheral()?.bxa_custom else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXACCentralManager.shared.addTask(taskID: taskID,
                                            characteristic: characteristic,
                                            commandData: commandString,
                                            successBlock: sucBlock,
                                            failureBlock: failedBlock)
    }

    private static func readPasswordData(taskID: MKBXACOperationID,
                                         cmdFlag flag: String,
                                         sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = "ea00" + flag + "00"
        guard let characteristic = MKBXACCentralManager.shared.peripheral()?.bxa_password else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXACCentralManager.shared.addTask(taskID: taskID,
                                            characteristic: characteristic,
                                            commandData: commandString,
                                            successBlock: sucBlock,
                                            failureBlock: failedBlock)
    }

    static func operationParamsErrorBlock(_ failedBlock: @escaping (Error) -> Void) {
        let error = NSError(domain: "com.moko.BLESDK",
                            code: 10001,
                            userInfo: ["errorInfo": "Params error"])
        failedBlock(error)
    }

    static func operationSetParamsErrorBlock(_ failedBlock: @escaping (Error) -> Void) {
        let error = NSError(domain: "com.moko.BLESDK",
                            code: -10001,
                            userInfo: ["errorInfo": "Set parameter error"])
        failedBlock(error)
    }

    static func operationCharacteristicErrorBlock(_ failedBlock: @escaping (Error) -> Void) {
        let error = NSError(domain: "com.moko.BXACCentralManager",
                            code: -999,
                            userInfo: ["errorInfo": "Characteristic error"])
        failedBlock(error)
    }
}
