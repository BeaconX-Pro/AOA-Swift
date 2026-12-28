# MK BeaconX Pro AC Tag iOS SDK (Swift)

Swift SDK for the **MK BeaconX Pro AC Tag (BXP-A-C / Quuppa)** Bluetooth beacons.

`SDK/` is a standalone Swift Package that only contains device communication and protocol parsing, with no business UI.

The SDK is a one-to-one Swift port of the original Objective-C module: protocol commands, validation rules, read/write ordering and protocol strings are preserved. Only the CTMediator / Target routing layer was intentionally left out.

- Repository: <https://github.com/BeaconX-Pro/AOA-Swift>
- SDK source: `SDK/Sources/MKBeaconXProACTag`
- Minimum iOS version: iOS 18.0, Xcode 16 or later

## Requirements

| Item | Version |
| --- | --- |
| iOS | 18.0+ |
| Xcode | 16.0+ |
| Swift | 6.0 |

## 1. Add the SDK to your app

The repository exposes the SDK at its root, so the whole repository can be used as a Swift Package dependency directly. The package manifest defines a single library product (`MKBeaconXProACTag`), so adding the dependency loads the SDK only.

### Option A: Xcode

1. Select **File > Add Package Dependencies…**.
2. Enter the repository URL:

   ```
   https://github.com/BeaconX-Pro/AOA-Swift.git
   ```

3. Add the **MKBeaconXProACTag** product to your app target.

### Option B: Package.swift

```swift
dependencies: [
    .package(url: "https://github.com/BeaconX-Pro/AOA-Swift.git", branch: "main")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: [
            .product(name: "MKBeaconXProACTag", package: "AOA-Swift")
        ]
    )
]
```

Pin to a release tag once available:

```swift
.package(url: "https://github.com/BeaconX-Pro/AOA-Swift.git", from: "1.0.0")
```

The SDK has a single external dependency, which Swift Package Manager resolves for you:

```swift
.package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftBleModule.git", from: "1.1.3")
```

### Option C: Source files

Copy `SDK/Sources/MKBeaconXProACTag` into your project and add `MKSwiftBleModule` through Swift Package Manager as shown above.

### Bluetooth permissions

Add the following keys to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Your app needs Bluetooth to communicate with the device.</string>
<key>NSBluetoothPeripheralUsageDescription</key>
<string>Your app needs Bluetooth to communicate with the device.</string>
```

## 2. Use the SDK

### 2.1 Scan for devices

```swift
import MKBeaconXProACTag

MKBXACCentralManager.shared.delegate = self
MKBXACCentralManager.shared.startScan()

func mk_bxa_receiveBeacon(_ beacon: MKBXACBaseBeacon) {
    // One parsed advertising frame per callback.
    // Use beacon.frameType to distinguish:
    // .paramInfoPosition, .triaxialData, .userDataPosition,
    // .productionTest, .quuppa
}
```

Beacon frame types:

| `frameType` | Class | Content |
| --- | --- | --- |
| `.paramInfoPosition` | `MKBXACParamInfoPositionBeacon` | Adv channel, interval, Tx power, battery, alarm status |
| `.triaxialData` | `MKBXACTriaxialDataBeacon` | X / Y / Z acceleration in mg |
| `.userDataPosition` | `MKBXACUserDataPositionBeacon` | Temperature, alarm count |
| `.productionTest` | `MKBXACProductionTestBeacon` | Voltage, MAC address, adv channel, interval, Tx power |
| `.quuppa` | `MKBXACQuuppaBeacon` | Device type, MAC address |

### 2.2 Connect

```swift
// Device protected by a connection password
MKBXACCentralManager.shared.connect(peripheral: peripheral, password: "123456") { peripheral in
    // Connected and authenticated
} failedBlock: { error in
    // Connection or password failure
}

// Device without a connection password
MKBXACCentralManager.shared.connect(peripheral: peripheral) { peripheral in
    // Connected
} failedBlock: { error in
    // Connection failure
}
```

To check whether a password is required before connecting:

```swift
MKBXACCentralManager.shared.readNeedPassword(peripheral: peripheral) { result in
    // "00" means no password is required, any other value means a password is required
    let state = result["state"] as? String
} failedBlock: { error in
}
```

Connection status changes are broadcast through `Notification.Name.mk_bxa_peripheralConnectStateChanged`; the reason of a device-initiated disconnect is delivered with `Notification.Name.mk_bxa_deviceDisconnectType` (`type` is `01` password timeout, `02` password changed, `03` factory reset, `04` power off).

### 2.3 Read data

`MKBXACInterface` provides 19 read APIs, for instance:

```swift
MKBXACInterface.bxa_readMacAddress { result in
    let mac = (result as? [String: Any])?["result"] as? [String: Any]
} failedBlock: { error in
}
```

Available read APIs:

| API | Description |
| --- | --- |
| `bxa_readDeviceModel` | Product model |
| `bxa_readProductionDate` | Manufacture date |
| `bxa_readFirmware` | Firmware version |
| `bxa_readHardware` | Hardware version |
| `bxa_readSoftware` | Software version (used to detect Quuppa devices, `BXP-A-QH`) |
| `bxa_readManufacturer` | Manufacturer |
| `bxa_readMacAddress` | MAC address |
| `bxa_readThreeAxisDataParams` | Sampling rate, gravity range, motion threshold |
| `bxa_readTurnOffByButtonStatus` | Turn off by button |
| `bxa_readTriggerLEDIndicatorStatus` | LED indicator on trigger |
| `bxa_readBatteryVoltage` | Battery voltage (mV) |
| `bxa_readNormalAdvModeParam` | Normal advertising parameters |
| `bxa_readButtonTriggerAdvModeParam` | Button-triggered advertising parameters |
| `bxa_readStaticTriggerTime` | Power saving wait time |
| `bxa_readResetByButtonStatus` | Reset by button |
| `bxa_readSensorType` | Sensor capabilities |
| `bxa_readNFCButtonTriggerADVStatus` | NFC / button triggered connectable test advertising |
| `bxa_readQuuppaAdvModeParam` | Quuppa slot parameters |
| `bxa_readPasswordVerification` | Whether connection password verification is enabled |

### 2.4 Configure the device

The configuration extension of `MKBXACInterface` provides 13 APIs, for instance:

```swift
MKBXACInterface.bxa_configNormalAdvModeParam(model) {
    // Configuration succeeded
} failedBlock: { error in
}
```

`model` must conform to `MKBXACNormalAdvModeParamProtocol`. Button-triggered advertising uses `MKBXACButtonTriggerAdvModeParamProtocol`.

Available configuration APIs:

| API | Description |
| --- | --- |
| `bxa_configThreeAxisDataParams` | Sampling rate, gravity range, motion threshold |
| `bxa_configPowerOff` | Power off the device |
| `bxa_factoryReset` | Restore factory settings |
| `bxa_configTurnOffByButtonStatus` | Turn off by button |
| `bxa_configTriggerLEDIndicatorStatus` | LED indicator on trigger |
| `bxa_configNormalAdvModeParam` | Normal advertising parameters |
| `bxa_configButtonTriggerAdvModeParam` | Button-triggered advertising parameters |
| `bxa_configStaticTriggerTime` | Power saving wait time |
| `bxa_configResetByButtonStatus` | Reset by button |
| `bxa_configNFCButtonTriggerADVStatus` | NFC / button triggered connectable test advertising |
| `bxa_configQuuppaAdvModeParam` | Quuppa slot parameters |
| `bxa_configConnectPassword` | Change the connection password (max 16 characters) |
| `bxa_configPasswordVerification` | Enable or disable password verification |

### 2.5 3-axis data

```swift
// Enable or disable the accelerometer stream
MKBXACCentralManager.shared.notifyThreeAxisData(true)

// Values are delivered as strings in mg
NotificationCenter.default.addObserver(
    self,
    selector: #selector(receiveThreeAxisData(_:)),
    name: .mk_bxa_receiveThreeAxisData,
    object: nil
)
```

### 2.6 DFU

The device is upgraded through the Nordic DFU protocol, which is handled by the third-party `NordicDFU` library in the host app: select a firmware file, start the upgrade, report progress, and re-create the central manager after the device reboots. DFU is therefore not part of the SDK. After the upgrade, call `MKBXACCentralManager.sharedDealloc()` and `MKBXACCentralManager.shared.removeFromCentralList()` so the manager can be initialized again with a fresh peripheral before reconnecting.

## 3. SDK files

| File | Responsibility |
| --- | --- |
| `MKBXACCentralManager.swift` | Global manager: Bluetooth state, scanning, connection, disconnection, password verification, 3-axis notification |
| `MKBXACInterface.swift` | Device data read APIs (19) |
| `MKBXACInterfaceConfig.swift` | Device configuration APIs (13) |
| `MKBXACBaseBeacon.swift` | Advertising models (param info, 3-axis, user data, production test, Quuppa) |
| `MKBXACSDKDataAdopter.swift` | Advertising/response parsing and command building |
| `MKBXACOperation.swift` / `MKBXACTaskAdopter.swift` | Serial task queue, timeout handling and response parsing |
| `MKBXACPeripheral.swift` / `CBPeripheral+MKBXACAdd.swift` | Characteristic read/write wrappers |
| `MKBXACOperationID.swift` | 34 task identifiers |
| `MKBXACSDKDefines.swift` | Protocols, enums and delegate definitions |

## 4. Notes

- Bluetooth scanning, connection, password verification, the 3-axis stream and the Nordic DFU upgrade must be validated on a real device.
- Quuppa-specific features (turn off / reset by button, NFC triggered test advertising, two-slot advertising parameters) are only available on Quuppa devices, which are detected by reading the software version with `bxa_readSoftware` (`BXP-A-QH`).
