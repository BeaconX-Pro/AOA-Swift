import Foundation
import UIKit

/// 广播帧数据 model 的公共基类。
/// OC 中 index/frameIndex 是通过 NSObject 分类 + 关联对象实现的，
/// Swift 中改由公共基类提供，便于对同一个设备的广播帧进行替换和排序。
public class MKBXACScanFrameModel: MKBXACBaseBeacon {
    /// 用来标示数据model在设备列表或者设备信息广播帧数组里的index
    public var index = 0
    /*
     用来对同一个设备的广播帧进行排序，顺序为
     MKBXACParamInfoPositionFrameType/MKBXACTriaxialDataFrameType/MKBXACUserDataPositionFrameType三种广播帧对应MKBXACScanDeviceInfoCellModel
     MKBXACProductionTestFrameType对应MKBXACScanParamInfoCellModel
     注意，MKBXACTagInfoFrameType为每个section的第一个row数据，不在此进行排列了
     */
    public var frameIndex = 0
}

public enum MKBXACScanPageAdopter {

    /// 将扫描到的beacon数据转换成对应的cellModel
    /*
     如果beacon是:
     MKBXACParamInfoPositionFrameType:                   参数信息定位包(对应的dataModel是MKBXACScanDeviceInfoCellModel类型)
     MKBXACTriaxialDataFrameType:                 三轴数据定位包(对应的dataModel是MKBXACScanDeviceInfoCellModel类型)
     MKBXACUserDataPositionFrameType:                 用户数据定位包(对应的dataModel是MKBXACScanDeviceInfoCellModel类型)
     MKBXTProductionTestFrameType:                 产测广播帧(对应的dataModel是MKBXACScanParamInfoCellModel类型)
     MKBXACQuuppaFrameType: Quuppa产测广播帧(对应的dataModel是MKBXACScanQuuppaCellModel类型)
     如果不是其中的一种，则返回nil
     */
    public static func parseBeaconDatas(_ beacon: MKBXACBaseBeacon) -> MKBXACScanFrameModel? {
        if let tempModel = beacon as? MKBXACParamInfoPositionBeacon {
            //参数信息定位包
            let cellModel = MKBXACScanDeviceInfoCellModel()
            cellModel.advChannel = parseAdvChannel(tempModel.advChannel)
            cellModel.advInterval = parseAdvInterval(tempModel.advInterval)
            cellModel.txPower = parseAdvTxPower(tempModel.txPower)
            cellModel.alarmStatus = tempModel.alarmStatus ? "Triggerd" : "Standy"
            return cellModel
        }
        if beacon is MKBXACTriaxialDataBeacon {
            //三轴信息定位包
            return MKBXACScanDeviceInfoCellModel()
        }
        if let tempModel = beacon as? MKBXACUserDataPositionBeacon {
            //用户数据定位包
            let cellModel = MKBXACScanDeviceInfoCellModel()
            cellModel.temperature = "\(tempModel.temperature)℃"
            cellModel.alarmCount = tempModel.alarmCount
            return cellModel
        }
        if let tempModel = beacon as? MKBXACProductionTestBeacon {
            //产测广播帧
            let cellModel = MKBXACScanParamInfoCellModel()
            cellModel.advChannel = parseAdvChannel(tempModel.advChannel)
            cellModel.advInterval = parseAdvInterval(tempModel.advInterval)
            cellModel.txPower = parseAdvTxPower(tempModel.txPower)
            return cellModel
        }
        if let tempModel = beacon as? MKBXACQuuppaBeacon {
            //Quuppa产测广播帧
            let cellModel = MKBXACScanQuuppaCellModel()
            cellModel.devType = tempModel.devType
            return cellModel
        }
        return nil
    }

    static func parseBaseBeaconToInfoModel(_ beacon: MKBXACBaseBeacon) -> MKBXACScanInfoCellModel {
        let deviceModel = MKBXACScanInfoCellModel()
        deviceModel.identifier = beacon.peripheral?.identifier.uuidString ?? ""
        deviceModel.rssi = "\(beacon.rssi.intValue)"
        deviceModel.deviceName = beacon.deviceName ?? ""
        deviceModel.displayTime = "N/A"
        deviceModel.lastScanDate = Date().timeIntervalSince1970 * 1000
        deviceModel.connectEnable = beacon.connectEnable
        deviceModel.peripheral = beacon.peripheral

        if beacon.frameType == .paramInfoPosition, let tempInfoModel = beacon as? MKBXACParamInfoPositionBeacon {
            //如果是设备信息帧
            deviceModel.battery = tempInfoModel.battery + "%"
        } else if beacon.frameType == .productionTest, let tempModel = beacon as? MKBXACProductionTestBeacon {
            //如果是产测
            deviceModel.battery = tempModel.voltage + "mV"
            deviceModel.macAddress = tempModel.macAddress
        } else if beacon.frameType == .quuppa, let tempModel = beacon as? MKBXACQuuppaBeacon {
            //如果是Quuppa产测
            deviceModel.macAddress = tempModel.macAddress
        }

        guard let obj = parseBeaconDatas(beacon) else {
            return deviceModel
        }
        obj.index = 0
        obj.frameIndex = fetchFrameIndex(obj)
        deviceModel.advertiseList.append(obj)
        return deviceModel
    }

    /// 新扫描到的数据已经在列表的数据源中存在，则需要将扫描到的数据结合列表数据源中的数据进行处理
    /*
     如果beacon是参数信息定位包/三轴数据定位包/用户数据定位包，判断exsitModel的advertiseList列表数据源是否已经存在MKBXACScanDeviceInfoCellModel，如果存在，则更新其内容，如果不存在则生成之后加入advertiseList，如果是产测广播帧，则判断是否存在MKBXACScanParamInfoCellModel
     */
    static func updateInfoCellModel(_ exsitModel: MKBXACScanInfoCellModel, beaconData beacon: MKBXACBaseBeacon) {
        exsitModel.connectEnable = beacon.connectEnable
        exsitModel.peripheral = beacon.peripheral
        if let deviceName = beacon.deviceName, !deviceName.isEmpty {
            exsitModel.deviceName = deviceName
        }

        exsitModel.rssi = "\(beacon.rssi.intValue)"
        if exsitModel.lastScanDate > 0 {
            let space = Date().timeIntervalSince1970 * 1000 - exsitModel.lastScanDate
            if space > 10 {
                exsitModel.displayTime = "<->\(Int(space))ms"
                exsitModel.lastScanDate = Date().timeIntervalSince1970 * 1000
            }
        }
        if beacon.frameType == .paramInfoPosition, let tempInfoModel = beacon as? MKBXACParamInfoPositionBeacon {
            //如果是设备信息帧
            exsitModel.battery = tempInfoModel.battery + "%"
        } else if beacon.frameType == .productionTest, let tempModel = beacon as? MKBXACProductionTestBeacon {
            //如果是产测
            exsitModel.battery = tempModel.voltage + "mV"
            exsitModel.macAddress = tempModel.macAddress
        } else if beacon.frameType == .quuppa, let tempModel = beacon as? MKBXACQuuppaBeacon {
            //如果是Quuppa产测
            exsitModel.macAddress = tempModel.macAddress
        }

        if exsitModel.advertiseList.count > 0 {
            let exsitBeacon = exsitModel.advertiseList[0]
            var needRemove = false
            if exsitBeacon is MKBXACScanDeviceInfoCellModel {
                //当前是设备信息帧，
                if beacon.frameType == .productionTest || beacon.frameType == .quuppa {
                    needRemove = true
                }
            } else if exsitBeacon is MKBXACScanParamInfoCellModel {
                //当前是产测广播帧
                if beacon.frameType == .paramInfoPosition || beacon.frameType == .triaxialData
                    || beacon.frameType == .userDataPosition || beacon.frameType == .quuppa {
                    needRemove = true
                }
            } else if exsitBeacon is MKBXACScanQuuppaCellModel {
                //Quuppa产测广播帧
                if beacon.frameType == .paramInfoPosition || beacon.frameType == .triaxialData
                    || beacon.frameType == .userDataPosition || beacon.frameType == .productionTest {
                    needRemove = true
                }
            }
            if needRemove {
                //产测帧跟正常广播帧不共存
                exsitModel.advertiseList.removeAll()
                if let obj = parseBeaconDatas(beacon) {
                    obj.index = 0
                    obj.frameIndex = fetchFrameIndex(obj)
                    exsitModel.advertiseList.append(obj)
                }
                return
            }
        }

        var contain = false

        for model in exsitModel.advertiseList {
            if let cellModelModel = model as? MKBXACScanDeviceInfoCellModel {
                //Device info
                if beacon.frameType == .paramInfoPosition, let beaconModel = beacon as? MKBXACParamInfoPositionBeacon {
                    //参数信息定位包
                    cellModelModel.advChannel = parseAdvChannel(beaconModel.advChannel)
                    cellModelModel.advInterval = parseAdvInterval(beaconModel.advInterval)
                    cellModelModel.txPower = parseAdvTxPower(beaconModel.txPower)
                    cellModelModel.alarmStatus = beaconModel.alarmStatus ? "Triggerd" : "Standy"

                    contain = true
                } else if beacon.frameType == .triaxialData {
                    //三轴数据定位包
                    contain = true
                } else if beacon.frameType == .userDataPosition, let beaconModel = beacon as? MKBXACUserDataPositionBeacon {
                    //用户数据定位包
                    cellModelModel.temperature = "\(beaconModel.temperature)℃"
                    cellModelModel.alarmCount = beaconModel.alarmCount

                    contain = true
                }
            } else if let cellModel = model as? MKBXACScanParamInfoCellModel {
                //Parameter info
                if beacon.frameType == .productionTest, let beaconModel = beacon as? MKBXACProductionTestBeacon {
                    //产测广播帧
                    cellModel.advChannel = parseAdvChannel(beaconModel.advChannel)
                    cellModel.advInterval = parseAdvInterval(beaconModel.advInterval)
                    cellModel.txPower = parseAdvTxPower(beaconModel.txPower)

                    contain = true
                }
            } else if let cellModel = model as? MKBXACScanQuuppaCellModel {
                //Quuppa Parameter info
                if beacon.frameType == .quuppa, let beaconModel = beacon as? MKBXACQuuppaBeacon {
                    //Quuppa产测广播帧
                    cellModel.devType = beaconModel.devType

                    contain = true
                }
            }
        }
        if !contain {
            //未包含当前广播帧
            if let tempModel = parseBeaconDatas(beacon) {
                tempModel.frameIndex = fetchFrameIndex(tempModel)
                exsitModel.advertiseList.append(tempModel)
                tempModel.index = exsitModel.advertiseList.count - 1
            }
        }

        let sortedArray = exsitModel.advertiseList
            .compactMap { $0 as? MKBXACScanFrameModel }
            .sorted { $0.frameIndex < $1.frameIndex }
        exsitModel.advertiseList.removeAll()
        for (index, model) in sortedArray.enumerated() {
            model.index = index
            exsitModel.advertiseList.append(model)
        }
    }

    /// 根据不同的dataModel加载cell
    /*
     目前支持
     MKBXACScanDetialCell:            信息帧(对应的dataModel是MKBXACScanInfoCellModel类型)
     MKBXACScanDeviceInfoCell:        定位广播帧(对应的dataModel是MKBXACScanDeviceInfoCellModel类型)
     MKBXACScanParamInfoCell:           产测广播帧(对应的dataModel是MKBXACScanParamInfoCellModel类型)
     如果不是其中的一种，则返回一个初始化的UITableViewCell
     */
    @MainActor
    public static func loadCellWithTableView(_ tableView: UITableView, dataModel: MKBXACBaseBeacon) -> UITableViewCell {
        if let model = dataModel as? MKBXACScanDeviceInfoCellModel {
            //Device info
            let cell = MKBXACScanDeviceInfoCell.initCellWithTableView(tableView)
            cell.dataModel = model
            return cell
        }
        if let model = dataModel as? MKBXACScanParamInfoCellModel {
            //Parameter info
            let cell = MKBXACScanParamInfoCell.initCellWithTableView(tableView)
            cell.dataModel = model
            return cell
        }
        if let model = dataModel as? MKBXACScanQuuppaCellModel {
            //Quuppa Parameter info
            let cell = MKBXACScanQuuppaCell.initCellWithTableView(tableView)
            cell.dataModel = model
            return cell
        }
        return UITableViewCell(style: .default, reuseIdentifier: "MKBXACScanPageAdopterIdenty")
    }

    /// 根据不同的dataModel返回cell的高度
    /*
     目前支持
     根据UUID动态计算:
     180.f:                 定位广播帧(对应的dataModel是MKBXACScanDeviceInfoCellModel类型)
     100.f:                 产测广播帧(对应的dataModel是MKBXACScanParamInfoCellModel类型)
     如果不是其中的一种，则返回0
     */
    @MainActor
    public static func loadCellHeightWithDataModel(_ dataModel: MKBXACBaseBeacon) -> CGFloat {
        if dataModel is MKBXACScanDeviceInfoCellModel { return 155 }
        if dataModel is MKBXACScanParamInfoCellModel { return 95 }
        if dataModel is MKBXACScanQuuppaCellModel { return 55 }
        return 0
    }

    /// 根据传进来的model确定在设备信息帧的dataArray里面的排序号
    /*
     0:         MKBXACScanDeviceInfoCellModel
     1:         MKBXACScanParamInfoCellModel
     否则返回2，排在最后面
     */
    public static func fetchFrameIndex(_ dataModel: MKBXACBaseBeacon) -> Int {
        if dataModel is MKBXACScanDeviceInfoCellModel {
            //Device info
            return 0
        }
        if dataModel is MKBXACScanParamInfoCellModel {
            //Parameter info
            return 1
        }
        return 2
    }

    // MARK: - private method

    /*
     0:2401MHZ
     1:2402MHZ
     2:2426MHZ
     3:2480MHZ
     4:2481MHZ
     */
    private static func parseAdvChannel(_ channel: Int) -> String {
        if channel == 0 { return "2401MHZ" }
        if channel == 1 { return "2402MHZ" }
        if channel == 2 { return "2426MHZ" }
        if channel == 3 { return "2480MHZ" }
        if channel == 4 { return "2481MHZ" }
        if channel == 5 { return "2402 & 2481MHZ" }
        return ""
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
    private static func parseAdvInterval(_ interval: Int) -> String {
        if interval == 0 { return "10ms" }
        if interval == 1 { return "20ms" }
        if interval == 2 { return "50ms" }
        if interval == 3 { return "100ms" }
        if interval == 4 { return "200ms" }
        if interval == 5 { return "250ms" }
        if interval == 6 { return "500ms" }
        if interval == 7 { return "1000ms" }
        if interval == 8 { return "2000ms" }
        if interval == 9 { return "5000ms" }
        if interval == 10 { return "10000ms" }
        if interval == 11 { return "20000ms" }
        if interval == 12 { return "50000ms" }
        return ""
    }

    /*
     0: 3.33ms
     1: 10ms
     2: 20ms
     3: 33.33ms
     4: 50ms
     5: 100ms
     6: 111.11ms
     7: 125ms
     8: 142.85ms
     9: 166.66ms
     10: 200ms
     11: 250ms
     12: 333.33ms
     13: 500ms
     14: 1000ms
     15: 2000ms
     16: 5000ms
     17: 10000ms
     18: 20000ms
     19: 50000ms
     20: 100000ms
     */
    private static func parseQuuppaAdvInterval(_ interval: Int) -> String {
        if interval == 0 { return "3.33ms" }
        if interval == 1 { return "10ms" }
        if interval == 2 { return "20ms" }
        if interval == 3 { return "33.33ms" }
        if interval == 4 { return "50ms" }
        if interval == 5 { return "100ms" }
        if interval == 6 { return "111.11ms" }
        if interval == 7 { return "125ms" }
        if interval == 8 { return "142.85ms" }
        if interval == 9 { return "166.66ms" }
        if interval == 10 { return "200ms" }
        if interval == 11 { return "250ms" }
        if interval == 12 { return "333.33ms" }
        if interval == 13 { return "500ms" }
        if interval == 14 { return "1000ms" }
        if interval == 15 { return "2000ms" }
        if interval == 16 { return "5000ms" }
        if interval == 17 { return "10000ms" }
        if interval == 18 { return "20000ms" }
        if interval == 19 { return "50000ms" }
        if interval == 20 { return "100000ms" }
        return ""
    }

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
    private static func parseAdvTxPower(_ txPower: Int) -> String {
        if txPower == 0 { return "0dBm" }
        if txPower == 1 { return "+3dBm" }
        if txPower == 2 { return "+4dBm" }
        if txPower == 3 { return "-40dBm" }
        if txPower == 4 { return "-20dBm" }
        if txPower == 5 { return "-16dBm" }
        if txPower == 6 { return "-12dBm" }
        if txPower == 7 { return "-8dBm" }
        if txPower == 8 { return "-4dBm" }
        if txPower == 9 { return "-30dBm" }
        return ""
    }
}
