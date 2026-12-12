import Foundation
@preconcurrency import CoreBluetooth
import ObjectiveC

private nonisolated(unsafe) var bxaManufacturerKey: UInt8 = 0
private nonisolated(unsafe) var bxaDeviceModelKey: UInt8 = 0
private nonisolated(unsafe) var bxaProductDateKey: UInt8 = 0
private nonisolated(unsafe) var bxaHardwareKey: UInt8 = 0
private nonisolated(unsafe) var bxaSoftwareKey: UInt8 = 0
private nonisolated(unsafe) var bxaFirmwareKey: UInt8 = 0
private nonisolated(unsafe) var bxaCustomKey: UInt8 = 0
private nonisolated(unsafe) var bxaDisconnectTypeKey: UInt8 = 0
private nonisolated(unsafe) var bxaThreeSensorKey: UInt8 = 0
private nonisolated(unsafe) var bxaPasswordKey: UInt8 = 0
private nonisolated(unsafe) var bxaPasswordNotifySuccessKey: UInt8 = 0
private nonisolated(unsafe) var bxaDisconnectTypeNotifySuccessKey: UInt8 = 0
private nonisolated(unsafe) var bxaCustomNotifySuccessKey: UInt8 = 0

public extension CBPeripheral {
    // MARK: - 系统信息下面的特征

    /// R
    var bxa_manufacturer: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxaManufacturerKey) as? CBCharacteristic
    }

    /// R
    var bxa_deviceModel: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxaDeviceModelKey) as? CBCharacteristic
    }

    /// R
    var bxa_hardware: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxaHardwareKey) as? CBCharacteristic
    }

    /// R
    var bxa_software: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxaSoftwareKey) as? CBCharacteristic
    }

    /// R
    var bxa_firmware: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxaFirmwareKey) as? CBCharacteristic
    }

    /// R
    var bxa_productDate: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxaProductDateKey) as? CBCharacteristic
    }

    // MARK: - 自定义

    /// W/N
    var bxa_custom: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxaCustomKey) as? CBCharacteristic
    }

    /// N
    var bxa_disconnectType: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxaDisconnectTypeKey) as? CBCharacteristic
    }

    /// N
    var bxa_threeSensor: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxaThreeSensorKey) as? CBCharacteristic
    }

    /// W/N
    var bxa_password: CBCharacteristic? {
        objc_getAssociatedObject(self, &bxaPasswordKey) as? CBCharacteristic
    }

    func bxa_updateCharacterWithService(_ service: CBService) {
        let characteristicList = service.characteristics ?? []
        if service.uuid == CBUUID(string: "180A") {
            //设备信息
            for characteristic in characteristicList {
                switch characteristic.uuid.uuidString.uppercased() {
                case "2A24":
                    objc_setAssociatedObject(self, &bxaDeviceModelKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case "2A25":
                    objc_setAssociatedObject(self, &bxaProductDateKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case "2A26":
                    objc_setAssociatedObject(self, &bxaFirmwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case "2A27":
                    objc_setAssociatedObject(self, &bxaHardwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case "2A28":
                    objc_setAssociatedObject(self, &bxaSoftwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case "2A29":
                    objc_setAssociatedObject(self, &bxaManufacturerKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }

        if service.uuid == CBUUID(string: "AA00") {
            //自定义
            for characteristic in characteristicList {
                switch characteristic.uuid.uuidString.uppercased() {
                case "AA01":
                    objc_setAssociatedObject(self, &bxaCustomKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case "AA02":
                    objc_setAssociatedObject(self, &bxaDisconnectTypeKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case "AA03":
                    setNotifyValue(true, for: characteristic)
                    objc_setAssociatedObject(self, &bxaPasswordKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case "AA04":
                    objc_setAssociatedObject(self, &bxaThreeSensorKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
    }

    func bxa_updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        switch characteristic.uuid.uuidString.uppercased() {
        case "AA01":
            objc_setAssociatedObject(self, &bxaCustomNotifySuccessKey, NSNumber(value: true), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case "AA02":
            objc_setAssociatedObject(self, &bxaDisconnectTypeNotifySuccessKey, NSNumber(value: true), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case "AA03":
            objc_setAssociatedObject(self, &bxaPasswordNotifySuccessKey, NSNumber(value: true), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        default:
            break
        }
    }

    func bxa_connectSuccess() -> Bool {
        let customSuccess = (objc_getAssociatedObject(self, &bxaCustomNotifySuccessKey) as? NSNumber)?.boolValue ?? false
        let passwordSuccess = (objc_getAssociatedObject(self, &bxaPasswordNotifySuccessKey) as? NSNumber)?.boolValue ?? false
        let disconnectSuccess = (objc_getAssociatedObject(self, &bxaDisconnectTypeNotifySuccessKey) as? NSNumber)?.boolValue ?? false
        guard customSuccess, passwordSuccess, disconnectSuccess else { return false }
        guard bxa_manufacturer != nil,
              bxa_deviceModel != nil,
              bxa_hardware != nil,
              bxa_software != nil,
              bxa_firmware != nil,
              bxa_productDate != nil else { return false }
        guard bxa_password != nil,
              bxa_disconnectType != nil,
              bxa_custom != nil,
              bxa_threeSensor != nil else { return false }
        return true
    }

    func bxa_setNil() {
        objc_setAssociatedObject(self, &bxaManufacturerKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxaDeviceModelKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxaProductDateKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxaHardwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxaSoftwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxaFirmwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxaPasswordKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxaDisconnectTypeKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxaCustomKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxaThreeSensorKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxaPasswordNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxaDisconnectTypeNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &bxaCustomNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}
