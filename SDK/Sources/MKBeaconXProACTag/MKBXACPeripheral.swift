import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public final class MKBXACPeripheral: NSObject, MKSwiftBlePeripheralProtocol, @unchecked Sendable {
    public let peripheral: CBPeripheral

    public init(peripheral: CBPeripheral) {
        self.peripheral = peripheral
        super.init()
    }

    public func discoverServices() {
        peripheral.discoverServices([
            CBUUID(string: "180A"),   //厂商信息
            CBUUID(string: "AA00")    //自定义
        ])
    }

    public func discoverCharacteristics() {
        guard let services = peripheral.services else { return }
        for service in services {
            if service.uuid == CBUUID(string: "180A") {
                peripheral.discoverCharacteristics([
                    CBUUID(string: "2A24"), CBUUID(string: "2A25"),
                    CBUUID(string: "2A26"), CBUUID(string: "2A27"),
                    CBUUID(string: "2A28"), CBUUID(string: "2A29")
                ], for: service)
            } else if service.uuid == CBUUID(string: "AA00") {
                peripheral.discoverCharacteristics([
                    CBUUID(string: "AA01"), CBUUID(string: "AA02"),
                    CBUUID(string: "AA03"), CBUUID(string: "AA04")
                ], for: service)
            }
        }
    }

    public func updateCharacter(with service: CBService) {
        peripheral.bxa_updateCharacterWithService(service)
    }

    public func updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        peripheral.bxa_updateCurrentNotifySuccess(characteristic)
    }

    public var connectSuccess: Bool {
        peripheral.bxa_connectSuccess()
    }

    public func setNil() {
        peripheral.bxa_setNil()
    }
}
