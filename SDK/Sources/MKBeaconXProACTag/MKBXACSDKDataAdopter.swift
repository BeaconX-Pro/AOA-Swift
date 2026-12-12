import Foundation
import MKSwiftBleModule

public enum MKBXACSDKDataAdopter {
    /// 解析广播数据中的发射信道
    /// - Parameter string: 3位bit位
    /*
     000b ->0-> 2401MHZ
     001b ->1-> 2402MHZ
     010b ->2-> 2426MHZ
     011b ->3-> 2480MHZ
     100b ->4-> 2481MHZ
     101b ->5-> 2402 & 2481MHZ(Only for Quuppa)
     */
    public static func parseAdvChannel(_ string: String) -> Int {
        guard MKValidator.isValidString(string), string.count == 3 else { return 0 }
        switch string {
        case "000": return 0
        case "001": return 1
        case "010": return 2
        case "011": return 3
        case "100": return 4
        case "101": return 5
        default: return 0
        }
    }

    /// 解析广播数据中的信道发射功率
    /// - Parameter string: 4位bit位
    /*
     0000b ->0-> 0dBm
     0001b ->1-> +3dBm
     0010b ->2-> +4dBm
     0011b ->3-> -40dBm
     0100b ->4-> -20dBm
     0101b ->5-> -16dBm
     0110b ->6-> -12dBm
     0111b ->7-> -8dBm
     1000b ->8-> -4dBm
     1001b ->9-> -30dBm
     */
    public static func parseAdvTxPower(_ string: String) -> Int {
        guard MKValidator.isValidString(string), string.count == 4 else { return 0 }
        switch string {
        case "0000": return 0
        case "0001": return 1
        case "0010": return 2
        case "0011": return 3
        case "0100": return 4
        case "0101": return 5
        case "0110": return 6
        case "0111": return 7
        case "1000": return 8
        case "1001": return 9
        default: return 0
        }
    }

    /// 解析广播数据中的信道广播间隔
    /// - Parameter string: 7位bit位
    public static func parseAdvInterval(_ string: String) -> Int {
        guard MKValidator.isValidString(string), string.count == 7 else { return 0 }
        switch string {
        case "1101010": return 0
        case "1100101": return 1
        case "1010100": return 2
        case "1001010": return 3
        case "1000101": return 4
        case "1000100": return 5
        case "1000010": return 6
        case "1000001": return 7
        case "0000010": return 8
        case "0000101": return 9
        case "0001010": return 10
        case "0010100": return 11
        case "0100101": return 12
        default: return 0
        }
    }

    /// 解析Quuppa广播数据中的信道广播间隔
    /// - Parameter string: 7位bit位
    public static func parseQuuppaAdvInterval(_ string: String) -> Int {
        guard MKValidator.isValidString(string), string.count == 7 else { return 0 }
        switch string {
        case "1111110": return 0       // 3ms
        case "1101010": return 1       // 10ms
        case "1100101": return 2       // 20ms
        case "1011110": return 3       // 33ms
        case "1010100": return 4       // 50ms
        case "1001010": return 5       // 100ms
        case "1001001": return 6       // 111ms
        case "1001000": return 7       // 125ms
        case "1000111": return 8       // 142ms
        case "1000110": return 9       // 166ms
        case "1000101": return 10      // 200ms
        case "1000100": return 11      // 250ms
        case "1000011": return 12      // 333ms
        case "1000010": return 13      // 500ms
        case "1000001": return 14      // 1000ms
        case "0000010": return 15      // 2000ms
        case "0000101": return 16      // 5000ms
        case "0001010": return 17      // 10000ms
        case "0010100": return 18      // 20000ms
        case "0100101": return 19      // 50000ms
        case "0101010": return 20      // 100000ms
        default: return 0
        }
    }

    /// 解析广播数据中的电池电量百分比
    /// - Parameter string: 4bit位
    public static func parseAdvBattery(_ string: String) -> String {
        guard MKValidator.isValidString(string), string.count == 4 else { return "" }
        let binaryValue = "0000" + string
        let hexValue = MKSwiftBleSDKAdopter.getHexByBinary(binaryValue)
        let value = MKSwiftBleSDKAdopter.getDecimalWithHex(hexValue, range: NSRange(location: 0, length: hexValue.count))
        return "\(value * 10)"
    }

    /// 读取回来的txPower，转换成对应的Tx Power
    /*
     d8 ->0-> -40dBm
     e2 ->1-> -30dBm
     ec ->2-> -20dBm
     f0 ->3-> -16dBm
     f4 ->4-> -12dBm
     f8 ->5-> -8dBm
     fc ->6-> -4dBm
     00 ->7-> 0dBm
     03 ->8-> 3dBm
     04 ->9-> 4dBm
     */
    public static func parseTxPowerWithHex(_ hex: String) -> String {
        guard MKValidator.isValidString(hex),
              MKSwiftBleSDKAdopter.checkHexCharacter(hex),
              hex.count == 2 else { return "0" }
        switch hex {
        case "d8": return "0"
        case "e2": return "1"
        case "ec": return "2"
        case "f0": return "3"
        case "f4": return "4"
        case "f8": return "5"
        case "fc": return "6"
        case "00": return "7"
        case "03": return "8"
        case "04": return "9"
        default: return "0"
        }
    }

    public static func parseTxPowerCommandString(_ txPower: MKBXACTxPower) -> String {
        switch txPower {
        case .neg40dBm: return "d8"
        case .neg30dBm: return "e2"
        case .neg20dBm: return "ec"
        case .neg16dBm: return "f0"
        case .neg12dBm: return "f4"
        case .neg8dBm: return "f8"
        case .neg4dBm: return "fc"
        case .dBm0: return "00"
        case .dBm3: return "03"
        case .dBm4: return "04"
        }
    }

    public static func parseNormalAdvModeParamCommandString(
        _ param: any MKBXACNormalAdvModeParamProtocol
    ) -> String {
        if param.advInterval < 0 || param.advInterval > 65535
            || param.advDuration < 1 || param.advDuration > 65535
            || param.standbyDuration < 0 || param.standbyDuration > 65535 {
            return ""
        }
        let interval = MKSwiftBleSDKAdopter.fetchHexValue(UInt(param.advInterval), byteLen: 2)
        let txPower = parseTxPowerCommandString(param.txPower)
        let advDuration = MKSwiftBleSDKAdopter.fetchHexValue(UInt(param.advDuration), byteLen: 2)
        let standbyDuration = MKSwiftBleSDKAdopter.fetchHexValue(UInt(param.standbyDuration), byteLen: 2)
        let advChannel = MKSwiftBleSDKAdopter.fetchHexValue(UInt(param.advChannel.rawValue), byteLen: 1)
        return "ea013508" + interval + txPower + advDuration + standbyDuration + advChannel
    }

    public static func parseButtonTriggerAdvModeParamCommandString(
        _ param: any MKBXACButtonTriggerAdvModeParamProtocol
    ) -> String {
        if param.advInterval < 0 || param.advInterval > 65535
            || param.advDuration < 1 || param.advDuration > 65535 {
            return ""
        }
        let interval = MKSwiftBleSDKAdopter.fetchHexValue(UInt(param.advInterval), byteLen: 2)
        let txPower = parseTxPowerCommandString(param.txPower)
        let advDuration = MKSwiftBleSDKAdopter.fetchHexValue(UInt(param.advDuration), byteLen: 2)
        let triggerType = MKSwiftBleSDKAdopter.fetchHexValue(UInt(param.triggerType.rawValue), byteLen: 1)
        return "ea013606" + interval + txPower + advDuration + triggerType
    }

    public static func fetchThreeAxisDataRate(_ dataRate: MKBXACThreeAxisDataRate) -> String {
        switch dataRate {
        case .hz1: return "00"
        case .hz10: return "01"
        case .hz25: return "02"
        case .hz50: return "03"
        case .hz100: return "04"
        }
    }

    public static func fetchThreeAxisDataAG(_ ag: MKBXACThreeAxisDataAG) -> String {
        switch ag {
        case .g2: return "00"
        case .g4: return "01"
        case .g8: return "02"
        case .g16: return "03"
        }
    }
}
