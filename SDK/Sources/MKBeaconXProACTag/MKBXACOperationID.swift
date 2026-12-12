import Foundation

public enum MKBXACOperationID: Int, Sendable {
    case defaultTask = 0

    // MARK: - Read
    /// 读取产品型号
    case readDeviceModel = 1
    /// 读取生产日期
    case readProductDate = 2
    /// 读取固件版本
    case readFirmware = 3
    /// 读取硬件类型
    case readHardware = 4
    /// 读取软件版本
    case readSoftware = 5
    /// 读取厂商信息
    case readManufacturer = 6
    /// 读取产品类型
    case readDeviceType = 7

    // MARK: - 自定义读取
    /// 读取mac地址
    case readMacAddress = 8
    /// 读取三轴传感器参数
    case readThreeAxisDataParams = 9
    /// 读取按键关机
    case readTurnOffByButtonStatus = 10
    /// 读取触发 led 提醒状态
    case readTriggerLEDIndicatorStatus = 11
    /// 读取电池电压
    case readBatteryVoltage = 12
    /// 读取正常广播模式参数
    case readNormalAdvModeParam = 13
    /// 读取按键触发广播模式参数
    case readButtonTriggerAdvModeParam = 14
    /// 读取设备省电机制等待时长
    case readStaticTriggerTime = 15
    /// 读取按键复位功能
    case readResetByButtonStatus = 16
    /// 读取传感器类型
    case readSensorType = 17
    /// 读取按键/NFC 使能可连接产测广播
    case readNFCButtonTriggerADVStatus = 18
    /// 读取Quupa的广播通道参数
    case readQuuppaAdvModeParam = 19

    // MARK: - 自定义配置
    /// 配置三轴传感器参数
    case configThreeAxisDataParams = 20
    /// 关机
    case powerOff = 21
    /// 恢复出厂设置
    case factoryReset = 22
    /// 配置按键关机
    case configTurnOffByButtonStatus = 23
    /// 配置触发 led 提醒状态
    case configTriggerLEDIndicatorStatus = 24
    /// 配置正常广播模式参数
    case configNormalAdvModeParam = 25
    /// 配置按键触发广播模式参数
    case configButtonTriggerAdvModeParam = 26
    /// 配置设备省电机制等待时长
    case configStaticTriggerTime = 27
    /// 配置按键复位
    case configResetByButtonStatus = 28
    /// 配置按键/NFC 使能可连接产测广播
    case configNFCButtonTriggerADVStatus = 29
    /// 配置Quuppa广播模式参数
    case configQuuppaAdvModeParam = 30

    // MARK: - 密码特征
    /// 读取设备是否需要连接密码
    case readNeedPassword = 31

    // MARK: - 密码相关
    /// 连接密码
    case connectPassword = 32
    /// 修改密码
    case configConnectPassword = 33
    /// 配置是否需要连接密码
    case configPasswordVerification = 34
}
