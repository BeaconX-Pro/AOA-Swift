import Foundation
@preconcurrency import CoreBluetooth

final class MKBXACScanInfoCellModel: NSObject {
    /// 强业务相关，设备信息帧的广播数组，广播包(4种广播帧)、回应包广播帧会被添加到对应的设备信息帧的广播数组里面来
    lazy var advertiseList: [MKBXACBaseBeacon] = []
    var rssi = ""
    var connectEnable = false
    /// Scanned device identifier
    var identifier = ""
    /// Scanned devices
    var peripheral: CBPeripheral?
    var deviceName = "N/A"
    var battery = "N/A"
    var macAddress = "N/A"
    /// 用于记录本次扫到该设备距离上次扫到该设备的时间差，单位ms.
    var displayTime = "N/A"
    /// 上一次扫描到的时间
    var lastScanDate: TimeInterval = 0
}
