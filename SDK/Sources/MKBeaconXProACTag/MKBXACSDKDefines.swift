import Foundation

// MARK: - Central manager

public enum MKBXACCentralConnectStatus: Int, Sendable {
    case unknown = 0
    case connecting = 1
    case connected = 2
    case connectedFailed = 3
    case disconnect = 4
}

public enum MKBXACCentralManagerStatus: Int, Sendable {
    case unable = 0
    case enable = 1
}

// MARK: - Three axis

public enum MKBXACThreeAxisDataRate: Int, Sendable, CaseIterable {
    case hz1 = 0
    case hz10 = 1
    case hz25 = 2
    case hz50 = 3
    case hz100 = 4
}

public enum MKBXACThreeAxisDataAG: Int, Sendable, CaseIterable {
    case g2 = 0
    case g4 = 1
    case g8 = 2
    case g16 = 3
}

// MARK: - Adv params

/// -40dBm / -30dBm / -20dBm / -16dBm / -12dBm / -8dBm / -4dBm / 0dBm / 3dBm / 4dBm
public enum MKBXACTxPower: Int, Sendable, CaseIterable {
    case neg40dBm = 0
    case neg30dBm = 1
    case neg20dBm = 2
    case neg16dBm = 3
    case neg12dBm = 4
    case neg8dBm = 5
    case neg4dBm = 6
    case dBm0 = 7
    case dBm3 = 8
    case dBm4 = 9
}

public enum MKBXACAdvChannel: Int, Sendable, CaseIterable {
    case mhz2401 = 0
    case mhz2402 = 1
    case mhz2426 = 2
    case mhz2480 = 3
    case mhz2481 = 4
}

public enum MKBXACButtonTriggerType: Int, Sendable, CaseIterable {
    case noTrigger = 0
    case single = 1
    case twice = 2
    case three = 3
}

public enum MKBXACQuuppaSlotType: Int, Sendable, CaseIterable {
    case aq1 = 0
    case aq2 = 1
}

// MARK: - Param protocols

public protocol MKBXACNormalAdvModeParamProtocol {
    /// Device advertising interval.0ms ~ 65535ms.
    var advInterval: Int { get }
    /// Device broadcast power.
    var txPower: MKBXACTxPower { get }
    /// Device broadcast duration.1s ~ 65535s.
    var advDuration: Int { get }
    /// Device standby time.0s ~ 65535s.
    var standbyDuration: Int { get }
    /// Broadcast channel frequency.
    var advChannel: MKBXACAdvChannel { get }
}

public protocol MKBXACButtonTriggerAdvModeParamProtocol {
    /// Device advertising interval.0ms ~ 65535ms.
    var advInterval: Int { get }
    /// Device broadcast power.
    var txPower: MKBXACTxPower { get }
    /// Device broadcast duration.1s ~ 65535s.
    var advDuration: Int { get }
    /// Trigger Type.
    var triggerType: MKBXACButtonTriggerType { get }
}

// MARK: - Delegate

public protocol MKBXACCentralManagerScanDelegate: AnyObject {
    /// Scan to new device.
    func mk_bxa_receiveBeacon(_ beacon: MKBXACBaseBeacon)
    /// Starts scanning equipment.
    func mk_bxa_startScan()
    /// Stops scanning equipment.
    func mk_bxa_stopScan()
}

public extension MKBXACCentralManagerScanDelegate {
    func mk_bxa_startScan() {}
    func mk_bxa_stopScan() {}
}
