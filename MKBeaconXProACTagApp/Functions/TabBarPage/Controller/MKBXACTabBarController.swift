import UIKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public protocol MKBXACTabBarControllerDelegate: AnyObject {
    /// 返回到扫描页面，肯定需要开启扫描，当dfu升级之后返回扫描页面，则需要重新设置扫描代理
    /// - Parameter need: YES:DFU升级情况下返回，需要设置扫描代理,NO:不需要重设代理
    func mk_bxa_needResetScanDelegate(_ need: Bool)
}

public final class MKBXACTabBarController: UITabBarController {
    public weak var bxaDelegate: MKBXACTabBarControllerDelegate?

    /// 当触发
    /// 01:表示连接成功后，1分钟内没有通过密码验证（未输入密码，或者连续输入密码错误）认为超时，返回结果， 然后断开连接
    /// 02:修改密码成功后，返回结果，断开连接
    /// 03:恢复出厂设置
    /// 04:关机
    private var disconnectType = false

    /// 设备如果正在进行dfu，会出现断开连接让设备进入升级模式的现象，
    private var dfu = false

    deinit {
        NSLog("MKBXACTabBarController销毁")
        NotificationCenter.default.removeObserver(self)
    }

    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if !(navigationController?.viewControllers.contains(self) ?? false) {
            MKBXACCentralManager.shared.disconnect()
        }
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubPages()
        addNotifications()
    }

    private func addNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(gotoScanPage),
            name: Notification.Name("mk_bxa_popToRootViewControllerNotification"),
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(dfuUpdateComplete),
            name: Notification.Name("mk_bxa_centralDeallocNotification"),
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(centralManagerStateChanged),
            name: .mk_bxa_centralManagerStateChanged,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(disconnectTypeNotification(_:)),
            name: .mk_bxa_deviceDisconnectType,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(deviceConnectStateChanged),
            name: .mk_bxa_peripheralConnectStateChanged,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(deviceStartDFUProcess),
            name: Notification.Name("mk_bxa_startDfuProcessNotification"),
            object: nil
        )
    }

    @objc private func gotoScanPage() {
        dismiss(animated: true) { [weak self] in
            self?.bxaDelegate?.mk_bxa_needResetScanDelegate(false)
        }
    }

    @objc private func dfuUpdateComplete() {
        dismiss(animated: true) { [weak self] in
            self?.bxaDelegate?.mk_bxa_needResetScanDelegate(true)
        }
    }

    @objc private func disconnectTypeNotification(_ note: Notification) {
        let type = note.userInfo?["type"] as? String ?? ""
        // 02:修改密码成功后，返回结果，断开连接
        // 03:恢复出厂设置
        // 04:关机
        disconnectType = true
        if type == "02" {
            showAlertWithMsg("Modify password success! Please reconnect the Device.", title: "")
            return
        }
        if type == "03" {
            showAlertWithMsg("Factory reset successfully!Please reconnect the device.", title: "Factory Reset")
            return
        }
        if type == "04" {
            gotoScanPage()
        }
    }

    @objc private func centralManagerStateChanged() {
        if disconnectType || dfu { return }
        if MKBXACCentralManager.shared.centralStatus() != .enable {
            showAlertWithMsg("The current system of bluetooth is not available!", title: "Dismiss")
        }
    }

    @objc private func deviceConnectStateChanged() {
        if disconnectType || dfu { return }
        showAlertWithMsg("The device is disconnected.", title: "Dismiss")
    }

    @objc private func deviceStartDFUProcess() {
        dfu = true
    }

    private func showAlertWithMsg(_ msg: String, title: String) {
        // 让setting页面推出的alert消失
        NotificationCenter.default.post(name: Notification.Name("mk_bxa_needDismissAlert"), object: nil)
        // 让所有MKPickView消失
        NotificationCenter.default.post(
            name: Notification.Name("mk_customUIModule_dismissPickView"),
            object: nil
        )

        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.gotoScanPage()
        }))
        alertView.showAlert(
            title: title,
            message: msg,
            notificationName: "mk_bxa_needDismissAlert"
        )
    }

    private func loadSubPages() {
        let slotPage: UIViewController
        if MKBXACConnectManager.shared.isQuuppa {
            slotPage = MKBXACQuuppaSlotConfigController()
        } else {
            slotPage = MKBXACSlotConfigController()
        }
        slotPage.tabBarItem.title = "ADVERTISEMENT"
        slotPage.tabBarItem.image = bxaImage("bxa_slotTabBarItemUnselected.png")
        slotPage.tabBarItem.selectedImage = bxaImage("bxa_slotTabBarItemSelected.png")
        let slotNav = MKSwiftBaseNavigationController(rootViewController: slotPage)

        let settingPage = MKBXACSettingController()
        settingPage.tabBarItem.title = "SETTING"
        settingPage.tabBarItem.image = bxaImage("bxa_settingTabBarItemUnselected.png")
        settingPage.tabBarItem.selectedImage = bxaImage("bxa_settingTabBarItemSelected.png")
        let settingNav = MKSwiftBaseNavigationController(rootViewController: settingPage)

        let devicePage = MKBXACDeviceInfoController()
        devicePage.tabBarItem.title = "DEVICE"
        devicePage.tabBarItem.image = bxaImage("bxa_deviceTabBarItemUnselected.png")
        devicePage.tabBarItem.selectedImage = bxaImage("bxa_deviceTabBarItemSelected.png")
        let deviceNav = MKSwiftBaseNavigationController(rootViewController: devicePage)

        viewControllers = [slotNav, settingNav, deviceNav]
    }
}
