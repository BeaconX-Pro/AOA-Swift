import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXACSettingController: MKSwiftBaseViewController {
    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        return tableView
    }()

    private var section0List: [MKSwiftNormalTextCellModel] = []
    private var section1List: [MKSwiftNormalTextCellModel] = []
    private var section2List: [MKSwiftNormalTextCellModel] = []
    private var section3List: [MKSwiftNormalTextCellModel] = []

    private var dfuModule = false
    private var passwordAsciiStr = ""
    private var confirmAsciiStr = ""

    deinit {
        NSLog("MKBXACSettingController销毁")
        NotificationCenter.default.removeObserver(self)
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if dfuModule { return }
        loadSection1Datas()
        tableView.reloadSections(IndexSet(integer: 1), with: .none)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(deviceStartDFUProcess),
            name: Notification.Name("mk_bxa_startDfuProcessNotification"),
            object: nil
        )
    }

    public override func leftButtonMethod() {
        NotificationCenter.default.post(
            name: Notification.Name("mk_bxa_popToRootViewControllerNotification"),
            object: nil
        )
    }

    @objc private func deviceStartDFUProcess() {
        dfuModule = true
    }

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        if MKBXACConnectManager.shared.axisType != 0 && !MKBXACConnectManager.shared.isQuuppa {
            // Quuppa没有该选项
            let cellModel1 = MKSwiftNormalTextCellModel()
            cellModel1.showRightIcon = true
            cellModel1.leftMsg = "3-axis accelerometer"
            cellModel1.methodName = "pushAxisAccelerometerPage"
            section0List.append(cellModel1)
        }

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.showRightIcon = true
        cellModel2.leftMsg = "Quick switch"
        cellModel2.methodName = "pushQuickSwitchPage"
        section0List.append(cellModel2)

        if MKBXACConnectManager.shared.isQuuppa {
            // Quuppa新增远程关机选项
            let cellModel3 = MKSwiftNormalTextCellModel()
            cellModel3.showRightIcon = true
            cellModel3.leftMsg = "Turn off Beacon"
            cellModel3.methodName = "powerOff"
            section0List.append(cellModel3)
        }
    }

    @objc private func pushAxisAccelerometerPage() {
        navigationController?.pushViewController(MKBXACAccelerationController(), animated: true)
    }

    @objc private func pushQuickSwitchPage() {
        navigationController?.pushViewController(MKBXACQuickSwitchController(), animated: true)
    }

    @objc private func powerOff() {
        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "Cancel", handler: {}))
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.commandPowerOff()
        }))
        alertView.showAlert(
            title: "Warning!",
            message: "Are you sure to turn off the Beacon?Please make sure the Beacon has a button to turn on!",
            notificationName: "mk_bxa_needDismissAlert"
        )
    }

    private func commandPowerOff() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXACInterface.bxa_configPowerOff(sucBlock: {
            MKSwiftHudManager.shared.hide()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func loadSection1Datas() {
        section1List.removeAll()
        if MKBXACConnectManager.shared.needPassword {
            let resetModel = MKSwiftNormalTextCellModel()
            resetModel.leftMsg = "Reset Beacon"
            resetModel.showRightIcon = true
            resetModel.methodName = "factoryReset"
            section1List.append(resetModel)
        }
        if !MKBXACConnectManager.shared.password.isEmpty && MKBXACConnectManager.shared.needPassword {
            // 是否能够修改密码取决于用户是否是输入密码这种情况进来的
            let passwordModel = MKSwiftNormalTextCellModel()
            passwordModel.leftMsg = "Modify password"
            passwordModel.showRightIcon = true
            passwordModel.methodName = "configPassword"
            section1List.append(passwordModel)
        }
    }

    @objc private func configPassword() {
        let passwordField = MKSwiftAlertViewTextField(
            textValue: "",
            placeholder: "Enter new password",
            textFieldType: .normal,
            maxLength: 16,
            handler: { [weak self] text in
                self?.passwordAsciiStr = text
            }
        )
        let confirmField = MKSwiftAlertViewTextField(
            textValue: "",
            placeholder: "Enter new password again",
            textFieldType: .normal,
            maxLength: 16,
            handler: { [weak self] text in
                self?.confirmAsciiStr = text
            }
        )

        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "Cancel", handler: {}))
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.setPasswordToDevice()
        }))
        alertView.addTextField(passwordField)
        alertView.addTextField(confirmField)
        alertView.showAlert(
            title: "Modify password",
            message: "Note:The password should not be exceed 16 characters in length.",
            notificationName: "mk_bxb_needDismissAlert"
        )
    }

    private func setPasswordToDevice() {
        let password = passwordAsciiStr
        let confirmPassword = confirmAsciiStr
        guard !password.isEmpty,
              !confirmPassword.isEmpty,
              password.utf16.count <= 16,
              confirmPassword.utf16.count <= 16 else {
            view.showCentralToast("Length error.")
            return
        }
        guard password == confirmPassword else {
            view.showCentralToast("Password not match! Please try again.")
            return
        }
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXACInterface.bxa_configConnectPassword(password, sucBlock: {
            MKSwiftHudManager.shared.hide()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    @objc private func factoryReset() {
        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "Cancel", handler: {}))
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.sendResetCommandToDevice()
        }))
        alertView.showAlert(
            title: "Warning!",
            message: "Are you sure to reset the Beacon?",
            notificationName: "mk_bxa_needDismissAlert"
        )
    }

    private func sendResetCommandToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXACInterface.bxa_factoryReset(sucBlock: {
            MKSwiftHudManager.shared.hide()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func loadSection2Datas() {
        section2List.removeAll()
        let dfuModel = MKSwiftNormalTextCellModel()
        dfuModel.leftMsg = "DFU"
        dfuModel.showRightIcon = true
        dfuModel.methodName = "pushDFUPage"
        section2List.append(dfuModel)
    }

    @objc private func pushDFUPage() {
        navigationController?.pushViewController(MKBXACUpdateController(), animated: true)
    }

    private func loadSection3Datas() {
        if !MKBXACConnectManager.shared.isQuuppa {
            // Quuppa没有该选项
            let cellModel = MKSwiftNormalTextCellModel()
            cellModel.leftMsg = "Power saving configuration"
            cellModel.leftMsgTextFont = MKFont.font(13)
            cellModel.showRightIcon = true
            cellModel.methodName = "pushPowerConfigPage"
            section3List.append(cellModel)
        }
    }

    @objc private func pushPowerConfigPage() {
        navigationController?.pushViewController(MKBXACPowerConfigController(), animated: true)
    }

    private func loadSubViews() {
        defaultTitle = "SETTING"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }

    private func performMethod(named methodName: String) {
        guard !methodName.isEmpty else { return }
        let selector = NSSelectorFromString(methodName)
        guard responds(to: selector) else { return }
        perform(selector, with: nil)
    }

    private func model(at indexPath: IndexPath) -> MKSwiftNormalTextCellModel? {
        switch indexPath.section {
        case 0: return section0List[indexPath.row]
        case 1: return section1List[indexPath.row]
        case 2: return section2List[indexPath.row]
        case 3: return section3List[indexPath.row]
        default: return nil
        }
    }
}

extension MKBXACSettingController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int {
        4
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return section0List.count
        case 1: return section1List.count
        case 2: return section2List.count
        case 3: return section3List.count
        default: return 0
        }
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView,
                          cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        cell.dataModel = model(at: indexPath)
        return cell
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let cellModel = model(at: indexPath) else { return }
        performMethod(named: cellModel.methodName)
    }
}
