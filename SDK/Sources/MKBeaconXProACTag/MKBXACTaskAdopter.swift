import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public enum MKBXACTaskAdopter {
    public static func parseReadDataWithCharacteristic(_ characteristic: CBCharacteristic) -> [String: Any] {
        guard let readData = characteristic.value else { return [:] }
        print("+++++\(characteristic.uuid.uuidString)-----\(readData)")

        switch characteristic.uuid.uuidString.uppercased() {
        case "2A24":
            //产品型号
            let value = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["modeID": value], operationID: .readDeviceModel)
        case "2A25":
            //生产日期
            let value = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["productionDate": value], operationID: .readProductDate)
        case "2A26":
            //firmware
            let value = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["firmware": value], operationID: .readFirmware)
        case "2A27":
            //hardware
            let value = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["hardware": value], operationID: .readHardware)
        case "2A28":
            //soft ware
            let value = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["software": value], operationID: .readSoftware)
        case "2A29":
            //manufacturerKey
            let value = String(data: readData, encoding: .utf8) ?? ""
            return dataParserGetDataSuccess(["manufacturer": value], operationID: .readManufacturer)
        case "AA01":
            return parseCustomData(readData)
        case "AA03":
            //密码相关
            return parsePasswordData(readData)
        default:
            return [:]
        }
    }

    public static func parseWriteDataWithCharacteristic(_ characteristic: CBCharacteristic) -> [String: Any] {
        return [:]
    }

    // MARK: - 数据解析

    private static func parsePasswordData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        guard readString.bleSubstring(from: 0, length: 2) == "eb" else { return [:] }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(
            readString, range: NSRange(location: 6, length: 2)
        )
        guard readData.count == dataLen + 4 else { return [:] }

        let flag = readString.bleSubstring(from: 2, length: 2)
        let cmd = readString.bleSubstring(from: 4, length: 2)
        let content = readString.bleSubstring(from: 8, length: dataLen * 2)
        //不分包协议
        if flag == "00" {
            //读取
            return parsePasswordReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parsePasswordConfigData(content, cmd: cmd)
        }
        return [:]
    }

    private static func parsePasswordReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        _ = data
        var operationID: MKBXACOperationID = .defaultTask
        var resultDic: [String: Any] = [:]
        if cmd == "53" {
            //读取设备连接是否需要密码
            operationID = .readNeedPassword
            resultDic = ["state": content]
        }
        return dataParserGetDataSuccess(resultDic, operationID: operationID)
    }

    private static func parsePasswordConfigData(_ content: String, cmd: String) -> [String: Any] {
        var operationID: MKBXACOperationID = .defaultTask
        let success = content == "aa"
        if cmd == "51" {
            //验证密码
            operationID = .connectPassword
        } else if cmd == "52" {
            //修改密码
            operationID = .configConnectPassword
        } else if cmd == "53" {
            //是否需要密码验证
            operationID = .configPasswordVerification
        }
        return dataParserGetDataSuccess(["success": success], operationID: operationID)
    }

    private static func parseCustomData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        guard readString.bleSubstring(from: 0, length: 2) == "eb" else { return [:] }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(
            readString, range: NSRange(location: 6, length: 2)
        )
        guard readData.count == dataLen + 4 else { return [:] }

        let flag = readString.bleSubstring(from: 2, length: 2)
        let cmd = readString.bleSubstring(from: 4, length: 2)
        let content = readString.bleSubstring(from: 8, length: dataLen * 2)
        //不分包协议
        if flag == "00" {
            //读取
            return parseCustomReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parseCustomConfigData(content, cmd: cmd)
        }
        return [:]
    }

    private static func parseCustomReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        var operationID: MKBXACOperationID = .defaultTask
        var resultDic: [String: Any] = [:]

        if cmd == "20" {
            //读取MAC地址
            operationID = .readMacAddress
            let macAddress = [
                content.bleSubstring(from: 0, length: 2),
                content.bleSubstring(from: 2, length: 2),
                content.bleSubstring(from: 4, length: 2),
                content.bleSubstring(from: 6, length: 2),
                content.bleSubstring(from: 8, length: 2),
                content.bleSubstring(from: 10, length: 2)
            ].joined(separator: ":").uppercased()
            resultDic = ["macAddress": macAddress]
        } else if cmd == "21" {
            //读取三轴传感器参数
            operationID = .readThreeAxisDataParams
            resultDic = [
                "samplingRate": content.bleSubstring(from: 0, length: 2),
                "gravityReference": content.bleSubstring(from: 2, length: 2),
                "motionThreshold": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                    content, range: NSRange(location: 4, length: 2)
                )
            ]
        } else if cmd == "29" {
            //读取按键关机
            operationID = .readTurnOffByButtonStatus
            resultDic = ["isOn": content == "01"]
        } else if cmd == "30" {
            //读取触发led提醒状态
            operationID = .readTriggerLEDIndicatorStatus
            resultDic = ["isOn": content == "01"]
        } else if cmd == "31" {
            //读取电池电压
            operationID = .readBatteryVoltage
            resultDic = ["voltage": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 0, length: content.count)
            )]
        } else if cmd == "35" {
            //读取正常广播模式参数
            operationID = .readNormalAdvModeParam
            let advInteravl = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 0, length: 4)
            )
            let txPower = MKBXACSDKDataAdopter.parseTxPowerWithHex(content.bleSubstring(from: 4, length: 2))
            let advDuration = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 6, length: 4)
            )
            let standbyDuration = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 10, length: 4)
            )
            let advChannel = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 14, length: 2)
            )
            resultDic = [
                "advInteravl": advInteravl,
                "txPower": txPower,
                "advDuration": advDuration,
                "standbyDuration": standbyDuration,
                "advChannel": advChannel
            ]
        } else if cmd == "36" {
            //读取按键触发广播模式参数
            operationID = .readButtonTriggerAdvModeParam
            let advInteravl = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 0, length: 4)
            )
            let txPower = MKBXACSDKDataAdopter.parseTxPowerWithHex(content.bleSubstring(from: 4, length: 2))
            let advDuration = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 6, length: 4)
            )
            let triggerTrigger = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 10, length: 2)
            )
            resultDic = [
                "advInteravl": advInteravl,
                "txPower": txPower,
                "advDuration": advDuration,
                "triggerTrigger": triggerTrigger
            ]
        } else if cmd == "37" {
            //读取设备省电机制等待时长
            operationID = .readStaticTriggerTime
            resultDic = ["time": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 0, length: content.count)
            )]
        } else if cmd == "38" {
            //读取按键复位功能
            operationID = .readResetByButtonStatus
            resultDic = ["isOn": content == "01"]
        } else if cmd == "39" {
            //读取传感器类型
            operationID = .readSensorType
            resultDic = [
                "axisType": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                    content, range: NSRange(location: 0, length: 2)
                ),
                "temperatureType": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                    content, range: NSRange(location: 2, length: 2)
                ),
                "lightSensorType": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                    content, range: NSRange(location: 4, length: 2)
                ),
                "pirSensorType": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                    content, range: NSRange(location: 6, length: 2)
                ),
                "tofSensorType": MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                    content, range: NSRange(location: 8, length: 2)
                )
            ]
        } else if cmd == "3f" {
            //读取按键/NFC 使能可连接产测广播
            operationID = .readNFCButtonTriggerADVStatus
            resultDic = ["isOn": content == "01"]
        } else if cmd == "41" {
            //读取Quupa的广播通道参数
            operationID = .readQuuppaAdvModeParam
            let slotIndex = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 0, length: 2)
            )
            let advInteravl = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
                content, range: NSRange(location: 2, length: 4)
            )
            let txPower = MKBXACSDKDataAdopter.parseTxPowerWithHex(content.bleSubstring(from: 6, length: 2))
            resultDic = [
                "slotIndex": slotIndex,
                "advInteravl": advInteravl,
                "txPower": txPower
            ]
        }

        return dataParserGetDataSuccess(resultDic, operationID: operationID)
    }

    private static func parseCustomConfigData(_ content: String, cmd: String) -> [String: Any] {
        var operationID: MKBXACOperationID = .defaultTask
        let success = content == "aa"

        if cmd == "01" {
            //
        } else if cmd == "21" {
            //配置三轴传感器参数
            operationID = .configThreeAxisDataParams
        } else if cmd == "26" {
            //关机
            operationID = .powerOff
        } else if cmd == "28" {
            //恢复出厂设置
            operationID = .factoryReset
        } else if cmd == "29" {
            //配置按键关机
            operationID = .configTurnOffByButtonStatus
        } else if cmd == "30" {
            //配置触发 led 提醒状态
            operationID = .configTriggerLEDIndicatorStatus
        } else if cmd == "35" {
            //配置正常广播模式参数
            operationID = .configNormalAdvModeParam
        } else if cmd == "36" {
            //配置按键触发广播模式参数
            operationID = .configButtonTriggerAdvModeParam
        } else if cmd == "37" {
            //配置设备省电机制等待时长
            operationID = .configStaticTriggerTime
        } else if cmd == "38" {
            ///配置按键复位
            operationID = .configResetByButtonStatus
        } else if cmd == "3f" {
            ///配置按键/NFC 使能可连接产测广播
            operationID = .configNFCButtonTriggerADVStatus
        } else if cmd == "41" {
            ///配置Quuppa广播模式参数
            operationID = .configQuuppaAdvModeParam
        }

        return dataParserGetDataSuccess(["success": success], operationID: operationID)
    }

    private static func dataParserGetDataSuccess(_ returnData: [String: Any]?,
                                                 operationID: MKBXACOperationID) -> [String: Any] {
        guard let returnData else { return [:] }
        return ["returnData": returnData, "operationID": operationID.rawValue]
    }
}
