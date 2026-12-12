import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public enum MKBXACDataFrameType: Int, Sendable {
    case unknow = 0
    case paramInfoPosition = 1
    case triaxialData = 2
    case userDataPosition = 3
    case productionTest = 4
    case quuppa = 5
}

open class MKBXACBaseBeacon: NSObject {
    /// Frame type
    open var frameType: MKBXACDataFrameType = .unknow
    /// rssi
    open var rssi: NSNumber = 0
    open var connectEnable = false
    /// Scanned device identifier
    open var identifier = ""
    /// Scanned devices
    open var peripheral: CBPeripheral?
    /// Advertisement data of device
    open var advertiseData: Data?
    open var deviceName: String?

    open class func parseAdvData(_ advData: [String: Any]) -> MKBXACBaseBeacon {
        let beacon = MKBXACBaseBeacon()
        guard MKValidator.isValidDictionary(advData) else { return beacon }

        if let productionTestDic = advData[CBAdvertisementDataServiceDataKey] as? [CBUUID: Data],
           MKValidator.isValidDictionary(productionTestDic) {
            //BXP-A-C产测广播帧
            let data = productionTestDic[CBUUID(string: "EC01")]
            let content = data.map { MKSwiftBleSDKAdopter.hexStringFromData($0) } ?? ""
            if MKValidator.isValidString(content) {
                return MKBXACProductionTestBeacon.parseAdvertiseData(content)
            }
            return beacon
        }

        guard let deviceData = advData[CBAdvertisementDataManufacturerDataKey] as? Data,
              MKValidator.isValidData(deviceData),
              !deviceData.isEmpty else { return beacon }
        //广播帧
        let content = MKSwiftBleSDKAdopter.hexStringFromData(deviceData)
        if content.bleSubstring(from: 0, length: 4).uppercased() == "C700" {
            //Quuppa广播帧
            return MKBXACQuuppaBeacon.parseAdvertiseData(content.bleSubstring(from: 6, length: content.count - 6))
        }
        //BXP-A-C普通广播帧
        let type = content.bleSubstring(from: 6, length: 2)
        if type == "10" {
            //参数信息定位包
            return MKBXACParamInfoPositionBeacon.parseAdvertiseData(
                content.bleSubstring(from: 8, length: content.count - 8)
            )
        } else if type == "18" {
            //三轴数据定位包
            return MKBXACTriaxialDataBeacon.parseAdvertiseData(
                content.bleSubstring(from: 8, length: content.count - 8)
            )
        } else if type == "1c" {
            //用户数据定位包
            return MKBXACUserDataPositionBeacon.parseAdvertiseData(
                content.bleSubstring(from: 8, length: content.count - 8)
            )
        }
        return beacon
    }
}

public final class MKBXACParamInfoPositionBeacon: MKBXACBaseBeacon {
    /*
     0:2401MHZ
     1:2402MHZ
     2:2426MHZ
     3:2480MHZ
     4:2481MHZ
     */
    public var advChannel = 0
    public var alarmStatus = false
    /// 100%
    public var battery = ""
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
    public var advInterval = 0
    /*
     0: 0dBm
     1: +3dBm
     2: +4dBm
     3: -40dBm
     4: -20dBm
     5: -16dBm
     6: -12dBm
     7: -8dBm
     8: -4dBm
     9: -30dBm
     */
    public var txPower = 0

    public class func parseAdvertiseData(_ advData: String) -> MKBXACParamInfoPositionBeacon {
        let beacon = MKBXACParamInfoPositionBeacon()
        beacon.frameType = .paramInfoPosition
        let binary1 = MKSwiftBleSDKAdopter.binaryByhex(advData.bleSubstring(from: 0, length: 2))
        beacon.advChannel = MKBXACSDKDataAdopter.parseAdvChannel(binary1.bleSubstring(from: 5, length: 3))
        beacon.txPower = MKBXACSDKDataAdopter.parseAdvTxPower(binary1.bleSubstring(from: 0, length: 4))
        let binary2 = MKSwiftBleSDKAdopter.binaryByhex(advData.bleSubstring(from: 2, length: 2))
        beacon.battery = MKBXACSDKDataAdopter.parseAdvBattery(binary2.bleSubstring(from: 0, length: 4))
        beacon.alarmStatus = binary2.bleSubstring(from: 4, length: 1) == "1"
        let binary3 = MKSwiftBleSDKAdopter.binaryByhex(advData.bleSubstring(from: 4, length: 2))
        beacon.advInterval = MKBXACSDKDataAdopter.parseAdvInterval(binary3.bleSubstring(from: 1, length: 7))
        return beacon
    }
}

public final class MKBXACTriaxialDataBeacon: MKBXACBaseBeacon {
    /// X-axis data.(mg)
    public var xData = ""
    /// Y-axis data.(mg)
    public var yData = ""
    /// Z-axis data.(mg)
    public var zData = ""

    public class func parseAdvertiseData(_ advData: String) -> MKBXACTriaxialDataBeacon {
        let beacon = MKBXACTriaxialDataBeacon()
        beacon.frameType = .triaxialData

        let xNumber = MKSwiftBleSDKAdopter.signedHexTurnToInt(advData.bleSubstring(from: 0, length: 2))
        beacon.xData = "\(xNumber * 16)"

        let yNumber = MKSwiftBleSDKAdopter.signedHexTurnToInt(advData.bleSubstring(from: 2, length: 2))
        beacon.yData = "\(yNumber * 16)"

        let zNumber = MKSwiftBleSDKAdopter.signedHexTurnToInt(advData.bleSubstring(from: 4, length: 2))
        beacon.zData = "\(zNumber * 16)"

        return beacon
    }
}

public final class MKBXACUserDataPositionBeacon: MKBXACBaseBeacon {
    public var temperature: NSNumber = 0
    public var alarmCount = ""

    public class func parseAdvertiseData(_ advData: String) -> MKBXACUserDataPositionBeacon {
        let beacon = MKBXACUserDataPositionBeacon()
        beacon.frameType = .userDataPosition

        beacon.temperature = NSNumber(
            value: MKSwiftBleSDKAdopter.signedHexTurnToInt(advData.bleSubstring(from: 0, length: 2))
        )
        beacon.alarmCount = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
            advData, range: NSRange(location: 2, length: 4)
        )

        return beacon
    }
}

public final class MKBXACProductionTestBeacon: MKBXACBaseBeacon {
    public var macAddress = ""
    /*
     0:2401MHZ
     1:2402MHZ
     2:2426MHZ
     3:2480MHZ
     4:2481MHZ
     5:2402 & 2481MHZ
     */
    public var advChannel = 0
    /// 3333mV
    public var voltage = ""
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
    public var advInterval = 0
    /*
     0: 0dBm
     1: +3dBm
     2: +4dBm
     3: -40dBm
     4: -20dBm
     5: -16dBm
     6: -12dBm
     7: -8dBm
     8: -4dBm
     9: -30dBm
     */
    public var txPower = 0

    public class func parseAdvertiseData(_ advData: String) -> MKBXACProductionTestBeacon {
        let beacon = MKBXACProductionTestBeacon()
        beacon.frameType = .productionTest

        beacon.voltage = MKSwiftBleSDKAdopter.getDecimalStringWithHex(
            advData, range: NSRange(location: 2, length: 4)
        )
        let tempMac = advData.bleSubstring(from: 6, length: 12).uppercased()
        beacon.macAddress = [
            tempMac.bleSubstring(from: 0, length: 2),
            tempMac.bleSubstring(from: 2, length: 2),
            tempMac.bleSubstring(from: 4, length: 2),
            tempMac.bleSubstring(from: 6, length: 2),
            tempMac.bleSubstring(from: 8, length: 2),
            tempMac.bleSubstring(from: 10, length: 2)
        ].joined(separator: ":")

        let advBinary = MKSwiftBleSDKAdopter.binaryByhex(advData.bleSubstring(from: 18, length: 2))
        beacon.advChannel = MKBXACSDKDataAdopter.parseAdvChannel(advBinary.bleSubstring(from: 5, length: 3))
        beacon.txPower = MKBXACSDKDataAdopter.parseAdvTxPower(advBinary.bleSubstring(from: 0, length: 4))
        let frequencyBinary = MKSwiftBleSDKAdopter.binaryByhex(advData.bleSubstring(from: 20, length: 2))
        beacon.advInterval = MKBXACSDKDataAdopter.parseAdvInterval(frequencyBinary.bleSubstring(from: 1, length: 7))

        return beacon
    }
}

public final class MKBXACQuuppaBeacon: MKBXACBaseBeacon {
    public var devType = ""
    public var macAddress = ""

    public class func parseAdvertiseData(_ advData: String) -> MKBXACQuuppaBeacon {
        let beacon = MKBXACQuuppaBeacon()
        beacon.frameType = .quuppa

        var index = 0

        beacon.devType = advData.bleSubstring(from: index, length: 2)
        index += 2

        index += 2

        let tempMac = advData.bleSubstring(from: index, length: 12).uppercased()
        beacon.macAddress = [
            tempMac.bleSubstring(from: 0, length: 2),
            tempMac.bleSubstring(from: 2, length: 2),
            tempMac.bleSubstring(from: 4, length: 2),
            tempMac.bleSubstring(from: 6, length: 2),
            tempMac.bleSubstring(from: 8, length: 2),
            tempMac.bleSubstring(from: 10, length: 2)
        ].joined(separator: ":")
        index += 12

        return beacon
    }
}
