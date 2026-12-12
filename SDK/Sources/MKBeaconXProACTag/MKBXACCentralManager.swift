import Foundation
@preconcurrency import CoreBluetooth
import MKSwiftBleModule

public extension Notification.Name {
    /// Notification of device connection status changes.
    nonisolated static let mk_bxa_peripheralConnectStateChanged = Notification.Name("mk_bxa_peripheralConnectStateChangedNotification")
    /// Notification of changes in the status of the Bluetooth Center.
    nonisolated static let mk_bxa_centralManagerStateChanged = Notification.Name("mk_bxa_centralManagerStateChangedNotification")
    /*
     After connecting the device, if no password is entered within one minute, it returns 0x01. After successful password change, it returns 0x02.The device reset ,it returns 0x03.Power Off the device ,it returns 0x04.
     */
    nonisolated static let mk_bxa_deviceDisconnectType = Notification.Name("mk_bxa_deviceDisconnectTypeNotification")
    nonisolated static let mk_bxa_receiveThreeAxisData = Notification.Name("mk_bxa_receiveThreeAxisDataNotification")
}

public final class MKBXACCentralManager: NSObject, @unchecked Sendable {
    private nonisolated(unsafe) static var _shared: MKBXACCentralManager?
    private static let sharedLock = NSLock()

    public static var shared: MKBXACCentralManager {
        sharedLock.lock()
        defer { sharedLock.unlock() }
        if let manager = _shared { return manager }
        let manager = MKBXACCentralManager()
        _shared = manager
        return manager
    }

    /// Destroy the MKBXACCentralManager singleton and the MKBLEBaseCentralManager singleton.
    /// After the dfu upgrade, you need to destroy these two and then reinitialize.
    public static func sharedDealloc() {
        MKSwiftBleBaseCentralManager.singleDealloc()
        sharedLock.lock()
        defer { sharedLock.unlock() }
        _shared = nil
    }

    /// Destroy the MKBXACCentralManager singleton and remove the manager list of MKBLEBaseCentralManager.
    public static func removeFromCentralList() {
        MKSwiftBleBaseCentralManager.shared.removeCentralManager()
        sharedLock.lock()
        defer { sharedLock.unlock() }
        _shared = nil
    }

    public weak var delegate: MKBXACCentralManagerScanDelegate?
    public private(set) var connectStatus: MKBXACCentralConnectStatus = .unknown

    private var sucBlock: ((CBPeripheral) -> Void)?
    private var failedBlock: ((Error) -> Void)?
    private var needPasswordBlock: (([String: Any]) -> Void)?
    private var password = ""
    private var readingNeedPassword = false
    private var characteristicWriteBlock: ((CBPeripheral, CBCharacteristic, Error?) -> Void)?

    private override init() {
        super.init()
        MKSwiftBleBaseCentralManager.shared.configCentralManager(self)
    }

    public func centralManager() -> CBCentralManager {
        MKSwiftBleBaseCentralManager.shared.centralManager
    }

    /// Currently connected devices
    public func peripheral() -> CBPeripheral? {
        MKSwiftBleBaseCentralManager.shared.peripheral()
    }

    /// Current Bluetooth center status
    public func centralStatus() -> MKBXACCentralManagerStatus {
        MKSwiftBleBaseCentralManager.shared.centralStatus == .enable ? .enable : .unable
    }

    /// Bluetooth Center starts scanning
    public func startScan() {
        let scanOptions: [String: Any] = [CBCentralManagerScanOptionAllowDuplicatesKey: true]
        MKSwiftBleBaseCentralManager.shared.scanForPeripherals(withServices: nil, options: scanOptions)
    }

    /// Bluetooth center stops scanning
    public func stopScan() {
        MKSwiftBleBaseCentralManager.shared.stopScan()
    }

    /// Read whether a connected device requires a password.
    public func readNeedPassword(peripheral: CBPeripheral,
                                 sucBlock: @escaping ([String: Any]) -> Void,
                                 failedBlock: @escaping @Sendable (Error) -> Void) {
        if readingNeedPassword {
            operationFailedBlock(message: "Device is busy now", failedBlock: failedBlock)
            return
        }
        readingNeedPassword = true
        needPasswordBlock = nil
        self.failedBlock = nil
        self.failedBlock = failedBlock

        needPasswordBlock = { [weak self] result in
            guard let self else { return }
            guard MKValidator.isValidDictionary(result) else {
                self.clearAllParams()
                self.operationFailedBlock(message: "Read Error", failedBlock: failedBlock)
                return
            }
            self.clearAllParams()
            self.runOnMain {
                sucBlock(result)
            }
        }

        let bxaPeripheral = MKBXACPeripheral(peripheral: peripheral)
        Task { @MainActor in
            do {
                _ = try await MKSwiftBleBaseCentralManager.shared.connectDevice(bxaPeripheral)
                self.confirmNeedPassword()
            } catch {
                self.clearAllParams()
                failedBlock(error)
            }
        }
    }

    /// Connect device function.
    public func connect(peripheral: CBPeripheral,
                        password: String,
                        sucBlock: @escaping (CBPeripheral) -> Void,
                        failedBlock: @escaping @Sendable (Error) -> Void) {
        guard MKValidator.isValidString(password),
              password.utf16.count <= 16,
              MKSwiftBleSDKAdopter.asciiString(password) else {
            operationFailedBlock(
                message: "The password should be no more than 16 characters.",
                failedBlock: failedBlock
            )
            return
        }
        self.password = ""
        self.password = password
        connectInternal(peripheral: peripheral, successBlock: { [weak self] peripheral in
            guard let self else { return }
            self.sucBlock = nil
            self.failedBlock = nil
            sucBlock(peripheral)
        }, failedBlock: { [weak self] error in
            guard let self else { return }
            self.sucBlock = nil
            self.failedBlock = nil
            failedBlock(error)
        })
    }

    /// Connect device function.
    public func connect(peripheral: CBPeripheral,
                        sucBlock: @escaping (CBPeripheral) -> Void,
                        failedBlock: @escaping @Sendable (Error) -> Void) {
        self.password = ""
        connectInternal(peripheral: peripheral, successBlock: { [weak self] peripheral in
            guard let self else { return }
            self.sucBlock = nil
            self.failedBlock = nil
            sucBlock(peripheral)
        }, failedBlock: { [weak self] error in
            guard let self else { return }
            self.sucBlock = nil
            self.failedBlock = nil
            failedBlock(error)
        })
    }

    public func disconnect() {
        MKSwiftBleBaseCentralManager.shared.disconnect()
    }

    /// Start a task for data communication with the device
    public func addTask(taskID: MKBXACOperationID,
                        characteristic: CBCharacteristic,
                        commandData: String,
                        successBlock: @escaping (Any) -> Void,
                        failureBlock: @escaping (Error) -> Void) {
        guard let operation = generateOperation(
            operationID: taskID,
            characteristic: characteristic,
            commandData: commandData,
            successBlock: successBlock,
            failureBlock: failureBlock
        ) else { return }
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    /// Start a task to read device characteristic data
    public func addReadTask(taskID: MKBXACOperationID,
                            characteristic: CBCharacteristic,
                            successBlock: @escaping (Any) -> Void,
                            failureBlock: @escaping (Error) -> Void) {
        guard let operation = generateReadOperation(
            operationID: taskID,
            characteristic: characteristic,
            successBlock: successBlock,
            failureBlock: failureBlock
        ) else { return }
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    public func addCharacteristicWriteBlock(_ block: ((CBPeripheral, CBCharacteristic, Error?) -> Void)?) {
        characteristicWriteBlock = nil
        characteristicWriteBlock = block
    }

    /// Monitor three-axis accelerometer data.
    @discardableResult
    public func notifyThreeAxisData(_ notify: Bool) -> Bool {
        guard connectStatus == .connected,
              let peripheral = peripheral(),
              let characteristic = peripheral.bxa_threeSensor else { return false }
        peripheral.setNotifyValue(notify, for: characteristic)
        return true
    }

    // MARK: - Private

    private func connectInternal(peripheral: CBPeripheral,
                                 successBlock: @escaping (CBPeripheral) -> Void,
                                 failedBlock: @escaping @Sendable (Error) -> Void) {
        sucBlock = nil
        sucBlock = successBlock
        self.failedBlock = nil
        self.failedBlock = failedBlock

        let bxaPeripheral = MKBXACPeripheral(peripheral: peripheral)
        Task { @MainActor in
            do {
                let connectedPeripheral = try await MKSwiftBleBaseCentralManager.shared.connectDevice(bxaPeripheral)
                if MKValidator.isValidString(self.password), self.password.utf16.count <= 16 {
                    //需要密码登录
                    self.sendPasswordToDevice()
                    return
                }
                //免密登录
                self.runOnMain {
                    self.connectStatus = .connected
                    NotificationCenter.default.post(name: .mk_bxa_peripheralConnectStateChanged, object: nil)
                    self.sucBlock?(connectedPeripheral)
                }
            } catch {
                failedBlock(error)
            }
        }
    }

    private func sendPasswordToDevice() {
        var lenString = String(format: "%1lx", UInt(password.utf16.count))
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        var commandData = "ea0151" + lenString
        for codeUnit in password.utf16 {
            commandData += String(format: "%1lx", UInt(codeUnit))
        }

        let operation = MKBXACOperation(operationID: .connectPassword, commandBlock: {
            if let characteristic = MKSwiftBleBaseCentralManager.shared.peripheral()?.bxa_password {
                MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(
                    commandData,
                    characteristic: characteristic,
                    type: .withResponse
                )
            }
        }, completeBlock: { [weak self] error, returnData in
            guard let self else { return }
            let result = returnData as? [String: Any]
            if error != nil || !MKValidator.isValidDictionary(result) || !(result?["success"] as? Bool ?? false) {
                //密码错误
                self.operationFailedBlock(message: "Password Error", failedBlock: self.failedBlock)
                return
            }
            //密码正确
            self.runOnMain {
                self.connectStatus = .connected
                NotificationCenter.default.post(name: .mk_bxa_peripheralConnectStateChanged, object: nil)
                if let peripheral = MKSwiftBleBaseCentralManager.shared.peripheral() {
                    self.sucBlock?(peripheral)
                }
            }
        })
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    private func confirmNeedPassword() {
        let commandData = "ea005300"
        let operation = MKBXACOperation(operationID: .readNeedPassword, commandBlock: {
            if let characteristic = MKSwiftBleBaseCentralManager.shared.peripheral()?.bxa_password {
                MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(
                    commandData,
                    characteristic: characteristic,
                    type: .withResponse
                )
            }
        }, completeBlock: { [weak self] _, returnData in
            guard let self else { return }
            //读取成功
            self.runOnMain {
                self.needPasswordBlock?(returnData as? [String: Any] ?? [:])
            }
        })
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    private func generateOperation(operationID: MKBXACOperationID,
                                   characteristic: CBCharacteristic,
                                   commandData: String,
                                   successBlock: @escaping (Any) -> Void,
                                   failureBlock: @escaping (Error) -> Void) -> MKBXACOperation? {
        guard MKSwiftBleBaseCentralManager.shared.readyToCommunication else {
            operationFailedBlock(
                message: "The current connection device is in disconnect",
                failedBlock: failureBlock
            )
            return nil
        }
        guard MKValidator.isValidString(commandData) else {
            operationFailedBlock(message: "The data sent to the device cannot be empty", failedBlock: failureBlock)
            return nil
        }

        return MKBXACOperation(operationID: operationID, commandBlock: {
            MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(
                commandData,
                characteristic: characteristic,
                type: .withResponse
            )
        }, completeBlock: { [weak self] error, returnData in
            guard let self else { return }
            if let error {
                self.runOnMain {
                    failureBlock(error)
                }
                return
            }
            guard let returnData else {
                self.operationFailedBlock(message: "Request data error", failedBlock: failureBlock)
                return
            }
            let resultDic: [String: Any] = [
                "msg": "success",
                "code": "1",
                "result": returnData
            ]
            self.runOnMain {
                successBlock(resultDic)
            }
        })
    }

    private func generateReadOperation(operationID: MKBXACOperationID,
                                       characteristic: CBCharacteristic,
                                       successBlock: @escaping (Any) -> Void,
                                       failureBlock: @escaping (Error) -> Void) -> MKBXACOperation? {
        guard MKSwiftBleBaseCentralManager.shared.readyToCommunication else {
            operationFailedBlock(
                message: "The current connection device is in disconnect",
                failedBlock: failureBlock
            )
            return nil
        }

        return MKBXACOperation(operationID: operationID, commandBlock: {
            MKSwiftBleBaseCentralManager.shared.peripheral()?.readValue(for: characteristic)
        }, completeBlock: { [weak self] error, returnData in
            guard let self else { return }
            if let error {
                self.runOnMain {
                    failureBlock(error)
                }
                return
            }
            guard let returnData else {
                self.operationFailedBlock(message: "Request data error", failedBlock: failureBlock)
                return
            }
            let resultDic: [String: Any] = [
                "msg": "success",
                "code": "1",
                "result": returnData
            ]
            self.runOnMain {
                successBlock(resultDic)
            }
        })
    }

    private func clearAllParams() {
        sucBlock = nil
        failedBlock = nil
        characteristicWriteBlock = nil
        if needPasswordBlock == nil { return }
        //读取是否需要密码
        disconnect()
        needPasswordBlock = nil
        readingNeedPassword = false
    }

    private func operationFailedBlock(message: String, failedBlock: ((Error) -> Void)?) {
        let error = NSError(
            domain: "com.moko.BXACCentralManager",
            code: -999,
            userInfo: ["errorInfo": message]
        )
        runOnMain {
            failedBlock?(error)
        }
    }

    private func runOnMain(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }

    private func convertAdvInfoToDict(_ info: MKBleAdvInfo) -> [String: Any] {
        var dict: [String: Any] = [:]
        if let localName = info.localName {
            dict[CBAdvertisementDataLocalNameKey] = localName
        }
        if let serviceUUIDs = info.serviceUUIDs {
            dict[CBAdvertisementDataServiceUUIDsKey] = serviceUUIDs
        }
        if let serviceData = info.serviceData {
            dict[CBAdvertisementDataServiceDataKey] = serviceData
        }
        if let manufacturerData = info.manufacturerData {
            dict[CBAdvertisementDataManufacturerDataKey] = manufacturerData
        }
        if let txPowerLevel = info.txPowerLevel {
            dict[CBAdvertisementDataTxPowerLevelKey] = NSNumber(value: txPowerLevel)
        }
        if let isConnectable = info.isConnectable {
            dict[CBAdvertisementDataIsConnectable] = isConnectable
        }
        return dict
    }
}

extension MKBXACCentralManager: MKSwiftBleCentralManagerProtocol {
    public func centralManagerDiscoverPeripheral(_ peripheral: CBPeripheral,
                                                 advertisementData: MKBleAdvInfo) {
        DispatchQueue.global().async { [weak self] in
            guard let self else { return }
            let advDict = self.convertAdvInfoToDict(advertisementData)
            print("\(advDict)")
            let deviceBeacon = MKBXACBaseBeacon.parseAdvData(advDict)
            if deviceBeacon.frameType == .unknow {
                return
            }
            deviceBeacon.identifier = peripheral.identifier.uuidString
            deviceBeacon.rssi = advertisementData.rssi
            deviceBeacon.peripheral = peripheral
            deviceBeacon.connectEnable = advertisementData.isConnectable ?? false
            if self.delegate != nil {
                DispatchQueue.main.async {
                    self.delegate?.mk_bxa_receiveBeacon(deviceBeacon)
                }
            }
        }
    }

    public func centralManagerStartScan() {
        delegate?.mk_bxa_startScan()
    }

    public func centralManagerStopScan() {
        delegate?.mk_bxa_stopScan()
    }

    public func centralManagerStateChanged(_ state: MKSwiftCentralManagerState) {
        NotificationCenter.default.post(name: .mk_bxa_centralManagerStateChanged, object: nil)
    }

    public func peripheralConnectStateChanged(_ state: MKSwiftPeripheralConnectState) {
        if readingNeedPassword {
            //正在读取lockState的时候不对连接状态做出回调
            return
        }
        //连接成功的判断必须是发送密码成功之后
        switch state {
        case .unknown:
            connectStatus = .unknown
        case .connecting:
            connectStatus = .connecting
        case .disconnect:
            connectStatus = .disconnect
        case .connectedFailed:
            connectStatus = .connectedFailed
        case .connected:
            break
        }
        NotificationCenter.default.post(name: .mk_bxa_peripheralConnectStateChanged, object: nil)
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            print("+++++++++++++++++接收数据出错")
            return
        }
        guard let value = characteristic.value else { return }
        let content = MKSwiftBleSDKAdopter.hexStringFromData(value)

        switch characteristic.uuid.uuidString.uppercased() {
        case "AA02":
            //引起设备断开连接的类型
            NotificationCenter.default.post(
                name: .mk_bxa_deviceDisconnectType,
                object: nil,
                userInfo: ["type": content.bleSubstring(from: 8, length: 2)]
            )
        case "AA04":
            //三轴数据
            let xData = MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 10, length: 2))
            let yData = MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 14, length: 2))
            let zData = MKSwiftBleSDKAdopter.signedHexTurnToInt(content.bleSubstring(from: 18, length: 2))
            NotificationCenter.default.post(
                name: .mk_bxa_receiveThreeAxisData,
                object: nil,
                userInfo: ["xData": "\(xData * 16)", "yData": "\(yData * 16)", "zData": "\(zData * 16)"]
            )
        default:
            break
        }
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didWriteValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        characteristicWriteBlock?(peripheral, characteristic, error)
        if error != nil {
            print("+++++++++++++++++发送数据出错")
            return
        }
    }
}
