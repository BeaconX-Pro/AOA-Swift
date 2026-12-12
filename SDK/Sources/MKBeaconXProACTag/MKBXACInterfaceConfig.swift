import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public extension MKBXACInterface {

    // MARK: - AA01 Custom

    /// Setting the sampling rate, scale and sensitivity of the 3-axis accelerometer sensor
    static func bxa_configThreeAxisDataParams(dataRate: MKBXACThreeAxisDataRate,
                                              acceleration: MKBXACThreeAxisDataAG,
                                              motionThreshold: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        guard motionThreshold >= 1, motionThreshold <= 255 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let rate = MKBXACSDKDataAdopter.fetchThreeAxisDataRate(dataRate)
        let ag = MKBXACSDKDataAdopter.fetchThreeAxisDataAG(acceleration)
        let threshold = MKSwiftBleSDKAdopter.fetchHexValue(UInt(motionThreshold), byteLen: 1)
        let commandString = "ea012103" + rate + ag + threshold
        configData(taskID: .configThreeAxisDataParams,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Setting device power off
    static func bxa_configPowerOff(sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        configData(taskID: .powerOff,
                   data: "ea012600",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Reset.
    static func bxa_factoryReset(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(taskID: .factoryReset,
                   data: "ea012800",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Turn off Beacon by button status.(Only for Quupaa)
    static func bxa_configTurnOffByButtonStatus(_ isOn: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ea01290101" : "ea01290100"
        configData(taskID: .configTurnOffByButtonStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the trigger LED indicator light reminder status.
    static func bxa_configTriggerLEDIndicatorStatus(_ isOn: Bool,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ea01300101" : "ea01300100"
        configData(taskID: .configTriggerLEDIndicatorStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Normal Broadcast Mode Parameters.
    static func bxa_configNormalAdvModeParam(_ param: any MKBXACNormalAdvModeParamProtocol,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let commandString = MKBXACSDKDataAdopter.parseNormalAdvModeParamCommandString(param)
        guard MKValidator.isValidString(commandString) else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        configData(taskID: .configNormalAdvModeParam,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Button trigger broadcast mode parameters.
    static func bxa_configButtonTriggerAdvModeParam(_ param: any MKBXACButtonTriggerAdvModeParamProtocol,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let commandString = MKBXACSDKDataAdopter.parseButtonTriggerAdvModeParamCommandString(param)
        guard MKValidator.isValidString(commandString) else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        configData(taskID: .configButtonTriggerAdvModeParam,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Static trigger time.
    static func bxa_configStaticTriggerTime(_ time: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        guard time >= 0, time <= 65535 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 2)
        let commandString = "ea013702" + value
        configData(taskID: .configStaticTriggerTime,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Reset Beacon by button status.(Only for Quupaa)
    static func bxa_configResetByButtonStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ea01380101" : "ea01380100"
        configData(taskID: .configResetByButtonStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure NFC/Button Trigger ADV status.(Only for Quupaa)
    static func bxa_configNFCButtonTriggerADVStatus(_ isOn: Bool,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ea013f0101" : "ea013f0100"
        configData(taskID: .configNFCButtonTriggerADVStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Quuppa Broadcast Mode Parameters.(Only for Quupaa)
    static func bxa_configQuuppaAdvModeParam(slotType: MKBXACQuuppaSlotType,
                                             advInterval: Int,
                                             txPower: MKBXACTxPower,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        guard advInterval >= 0, advInterval <= 65535 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        let slotString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(slotType.rawValue), byteLen: 1)
        let intervalHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(advInterval), byteLen: 2)
        let txPowerHex = MKBXACSDKDataAdopter.parseTxPowerCommandString(txPower)
        let channelString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(slotType.rawValue), byteLen: 1)
        let commandString = "ea014105" + slotString + intervalHex + txPowerHex + channelString
        configData(taskID: .configQuuppaAdvModeParam,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - AA07 密码相关

    /// Configure the current connection password of the device.
    static func bxa_configConnectPassword(_ password: String,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        guard MKValidator.isValidString(password), password.utf16.count <= 16 else {
            operationParamsErrorBlock(failedBlock)
            return
        }
        var commandData = ""
        for codeUnit in password.utf16 {
            commandData += String(format: "%1lx", UInt(codeUnit))
        }
        var lenString = String(password.utf16.count, radix: 16)
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        let commandString = "ea0152" + lenString + commandData
        configPasswordData(taskID: .configConnectPassword,
                           data: commandString,
                           sucBlock: sucBlock,
                           failedBlock: failedBlock)
    }

    /// Whether the device has enabled password verification when connecting.
    static func bxa_configPasswordVerification(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = isOn ? "ea01530101" : "ea01530100"
        configPasswordData(taskID: .configPasswordVerification,
                           data: commandString,
                           sucBlock: sucBlock,
                           failedBlock: failedBlock)
    }

    // MARK: - Private

    private static func configData(taskID: MKBXACOperationID,
                                   data: String,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXACCentralManager.shared.peripheral()?.bxa_custom else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXACCentralManager.shared.addTask(taskID: taskID,
                                            characteristic: characteristic,
                                            commandData: data,
                                            successBlock: { returnData in
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let success = boolValue(result?["success"])
            guard success else {
                operationSetParamsErrorBlock(failedBlock)
                return
            }
            sucBlock()
        }, failureBlock: failedBlock)
    }

    private static func configPasswordData(taskID: MKBXACOperationID,
                                           data: String,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        guard let characteristic = MKBXACCentralManager.shared.peripheral()?.bxa_password else {
            operationCharacteristicErrorBlock(failedBlock)
            return
        }
        MKBXACCentralManager.shared.addTask(taskID: taskID,
                                            characteristic: characteristic,
                                            commandData: data,
                                            successBlock: { returnData in
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let success = boolValue(result?["success"])
            guard success else {
                operationSetParamsErrorBlock(failedBlock)
                return
            }
            sucBlock()
        }, failureBlock: failedBlock)
    }

    private static func boolValue(_ value: Any?) -> Bool {
        if let value = value as? Bool { return value }
        if let value = value as? NSNumber { return value.boolValue }
        if let value = value as? NSString { return value.boolValue }
        return false
    }
}
