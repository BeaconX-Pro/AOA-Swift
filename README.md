# MK BeaconX Pro AC Tag iOS SDK（Swift）

本仓库包含两个部分：

| 目录 | 说明 |
| --- | --- |
| `MKBeaconXProACTagApp.xcodeproj` / `MKBeaconXProACTagApp/` | 可直接运行、可调试的 Xcode 示例工程，包含扫描、连接、Slot 配置、三轴传感器、省电配置、快捷开关、设置、DFU 等全部功能页面 |
| `SDK/` | 独立可交付给客户的 Swift Package，只包含设备通信与协议解析，不含任何业务 UI |

原始 Objective-C 工程 `MKBeaconXProACTag` 已一比一转换为 Swift，功能、协议命令、校验规则、读写顺序、文案、布局与资源保持一致；CTMediator / Target 相关代码按要求未做转换。

## 一、运行示例工程

1. 用 Xcode 打开 `MKBeaconXProACTagApp.xcodeproj`；
2. 选择 `MKBeaconXProACTagApp` scheme 和任意 iOS 18+ 真机；
3. 蓝牙扫描需要真机，模拟器可正常启动但搜不到设备。

工程使用 Swift Package Manager 依赖以下基础库，首次打开会自动拉取：

- MKBaseSwiftModule 1.1.2+
- MKSwiftBleModule 1.1.3+
- MKSwiftCustomUI 1.0.10+
- MKSwiftBeaconXCustomUI 1.0.0+
- SnapKit 5.6.0+
- IQKeyboardManagerSwift 7.0.0+（键盘避让与点击空白收起）
- NordicDFU 4.16.0+（固件升级页面）

## 二、SDK 接入（客户）

SDK 源码位于 `SDK/Sources/MKBeaconXProACTag`，运行环境 iOS 18+、Xcode 16+。

### 方式 1：Swift Package Manager（推荐）

把 `SDK` 目录作为本地 package 加入客户工程：

```swift
.package(path: "../SDK")
```

或把 `SDK` 目录推送到客户可访问的 Git 仓库后：

```swift
.package(url: "https://your-git-host/MKBeaconXProACTag.git", from: "1.0.0")
```

SDK 只依赖一个基础库，客户工程需同时加入：

```swift
.package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftBleModule.git", from: "1.1.3")
```

### 方式 2：源码方式

把 `SDK/Sources/MKBeaconXProACTag` 整个目录拖入客户工程 target，并同样通过 SPM 引入 `MKSwiftBleModule`。

### Info.plist 权限

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>需要蓝牙与设备通信</string>
<key>NSBluetoothPeripheralUsageDescription</key>
<string>需要蓝牙与设备通信</string>
```

## 三、SDK 使用流程

### 1. 扫描

```swift
import MKBeaconXProACTag

MKBXACCentralManager.shared.delegate = self

func mk_bxa_receiveBeacon(_ beacon: MKBXACBaseBeacon) {
    // beacon 为已解析的单条广播帧，按 frameType 区分参数信息帧、三轴帧、用户数据帧、产测帧、Quuppa 帧
}
```

### 2. 连接

```swift
// 需要密码
MKBXACCentralManager.shared.connect(peripheral: peripheral, password: "123456") { peripheral in
    // 连接成功
} failedBlock: { error in
    // 连接失败
}

// 不需要密码
MKBXACCentralManager.shared.connect(peripheral: peripheral) { peripheral in
    // 连接成功
} failedBlock: { error in
    // 连接失败
}
```

连接前可调用 `readNeedPassword(peripheral:sucBlock:failedBlock:)` 判断设备是否开启了连接密码校验。

### 3. 读取数据

`MKBXACInterface` 提供 19 个读取接口，例如：

```swift
MKBXACInterface.bxa_readMacAddress { result in
    // result 为设备回传的数据
} failedBlock: { error in
}
```

### 4. 配置设备

`MKBXACInterface` 的配置扩展提供 13 个配置接口，例如：

```swift
MKBXACInterface.bxa_configNormalAdvModeParam(model) {
    // 配置成功
} failedBlock: { error in
}
```

正常广播与按键触发广播的参数对象分别实现 `MKBXACNormalAdvModeParamProtocol` 与 `MKBXACButtonTriggerAdvModeParamProtocol`。

### 5. 三轴数据

```swift
// 开启/关闭三轴数据上报
MKBXACCentralManager.shared.notifyThreeAxisData(true)

// 数据通过通知回传：xData / yData / zData 均为字符串
NotificationCenter.default.addObserver(self,
                                       selector: #selector(receiveThreeAxisData(_:)),
                                       name: .mk_bxa_receiveThreeAxisData,
                                       object: nil)
```

### 6. DFU 升级

设备使用 Nordic DFU 协议，示例工程 `Functions/UpdatePage` 基于 `NordicDFU` 演示完整升级流程（选择文件、进度、成功/失败回调、升级完成后的中心管理器重建）。该逻辑依赖 App 层文件选择与进度展示，因此不在 SDK 内，可按 `MKBXACDFUModule.swift` 复用。

## 四、SDK 目录说明

| 文件 | 职责 |
| --- | --- |
| `MKBXACCentralManager.swift` | 全局管理中心：蓝牙状态、扫描、连接、断开、密码校验、三轴通知 |
| `MKBXACInterface.swift` | 设备数据读取接口（19 个） |
| `MKBXACInterfaceConfig.swift` | 设备配置接口（13 个） |
| `MKBXACBaseBeacon.swift` | 广播数据模型（参数信息帧 / 三轴帧 / 用户数据帧 / 产测帧 / Quuppa 帧） |
| `MKBXACSDKDataAdopter.swift` | 广播与回包数据解析、命令拼装 |
| `MKBXACOperation.swift` / `MKBXACTaskAdopter.swift` | 串行任务与超时控制、回包解析 |
| `MKBXACPeripheral.swift` / `CBPeripheral+MKBXACAdd.swift` | 特征读写封装 |
| `MKBXACOperationID.swift` | 34 个任务 ID |
| `MKBXACSDKDefines.swift` | 协议、枚举、代理 |

`ConnectManager`、`Functions`、`Expand`、`Resources` 属于示例 App，不随 SDK 交付。
