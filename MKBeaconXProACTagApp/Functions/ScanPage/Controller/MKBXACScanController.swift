import UIKit
@preconcurrency import CoreBluetooth
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI
import MKSwiftBeaconXCustomUI
import MKSwiftBleModule

public final class MKBXACScanController: MKSwiftBaseViewController {

    private let localPasswordKey = "mk_bxa_passwordKey"
    private let offsetX: CGFloat = 15
    private let searchButtonHeight: CGFloat = 40
    private let headerViewHeight: CGFloat = 70
    private let refreshInterval: TimeInterval = 0.5

    private var dataList: [MKBXACScanInfoCellModel] = []

    private lazy var buttonModel: MKSwiftBXScanSearchButtonModel = {
        let model = MKSwiftBXScanSearchButtonModel()
        model.placeholder = "Edit Filter"
        model.minSearchRssi = -100
        model.searchRssi = -100
        return model
    }()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .white
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private lazy var searchButton: MKSwiftBXScanSearchButton = {
        let button = MKSwiftBXScanSearchButton()
        button.delegate = self
        return button
    }()

    private lazy var refreshIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxaImage("bxa_scan_refreshIcon.png")
        return imageView
    }()

    private lazy var refreshButton: UIButton = {
        let button = UIButton(type: .custom)
        button.addTarget(self, action: #selector(refreshButtonPressed), for: .touchUpInside)
        return button
    }()

    private var scanTimer: DispatchSourceTimer?
    /// 定时刷新
    nonisolated(unsafe) private var observerRef: CFRunLoopObserver?
    /// 扫描到新的设备不能立即刷新列表，降低刷新频率
    private var isNeedRefresh = false
    /// 保存当前密码输入框ascii字符部分
    private var asciiText = ""

    deinit {
        NSLog("MKBXACScanController销毁")
        NotificationCenter.default.removeObserver(self)
        //移除runloop的监听
        if let observerRef = observerRef {
            CFRunLoopRemoveObserver(CFRunLoopGetCurrent(), observerRef, .commonModes)
        }
        MKBXACCentralManager.shared.stopScan()
        MKBXACCentralManager.removeFromCentralList()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        startRefresh()
    }

    // MARK: - super method
    public override func rightButtonMethod() {
        let vc = MKBXACAboutController()
        navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - event method
    @objc private func refreshButtonPressed() {
        if MKSwiftBleBaseCentralManager.shared.centralManager.state == .unauthorized {
            //用户未授权
            showAuthorizationAlert()
            return
        }
        if MKSwiftBleBaseCentralManager.shared.centralManager.state == .poweredOff {
            //用户关闭了系统蓝牙
            showBLEDisable()
            return
        }
        refreshButton.isSelected.toggle()
        refreshIcon.layer.removeAnimation(forKey: "mk_refreshAnimationKey")
        if !refreshButton.isSelected {
            //停止扫描
            MKBXACCentralManager.shared.stopScan()
            return
        }
        dataList.removeAll()
        tableView.reloadData()
        //刷新顶部设备数量
        defaultTitle = "DEVICE(\(dataList.count))"
        let animation = CABasicAnimation(keyPath: "transform.rotation.z")
        animation.duration = 2
        animation.fromValue = 0
        animation.toValue = 2 * Double.pi
        animation.autoreverses = false
        animation.repeatCount = .greatestFiniteMagnitude
        animation.isRemovedOnCompletion = false
        refreshIcon.layer.add(animation, forKey: "mk_refreshAnimationKey")
        MKBXACCentralManager.shared.startScan()
    }

    // MARK: - 刷新
    @objc private func startScanDevice() {
        refreshButton.isSelected = false
        refreshButtonPressed()
    }

    private func needRefreshList() {
        //标记需要刷新
        isNeedRefresh = true
        //唤醒runloop
        CFRunLoopWakeUp(CFRunLoopGetMain())
    }

    private func runloopObserver() {
        var timeInterval = Date().timeIntervalSince1970
        observerRef = CFRunLoopObserverCreateWithHandler(
            kCFAllocatorDefault,
            CFRunLoopActivity.allActivities.rawValue,
            true,
            0
        ) { [weak self] _, activity in
            guard let self = self, activity == .beforeWaiting else { return }
            //runloop空闲的时候刷新需要处理的列表,但是需要控制刷新频率
            let currentInterval = Date().timeIntervalSince1970
            if currentInterval - timeInterval < self.refreshInterval { return }
            timeInterval = currentInterval
            if self.isNeedRefresh {
                self.tableView.reloadData()
                self.defaultTitle = "DEVICE(\(self.dataList.count))"
                self.isNeedRefresh = false
            }
        }
        //添加监听，模式为kCFRunLoopCommonModes
        if let observerRef = observerRef {
            CFRunLoopAddObserver(CFRunLoopGetCurrent(), observerRef, .commonModes)
        }
    }

    private func updateDataWithBeacon(_ beacon: MKBXACBaseBeacon) {
        guard beacon.frameType != .unknow else { return }
        if !(buttonModel.searchMac ?? "").isEmpty || !(buttonModel.searchName ?? "").isEmpty {
            //如果打开了过滤，先看是否需要过滤设备名字
            //如果是设备信息帧,判断名字是否符合要求
            if beacon.rssi.intValue >= buttonModel.searchRssi {
                filterBeaconWithSearchMac(beacon)
            }
            return
        }
        if buttonModel.searchRssi > buttonModel.minSearchRssi {
            //开启rssi过滤
            if beacon.rssi.intValue >= buttonModel.searchRssi {
                processBeacon(beacon)
            }
            return
        }
        processBeacon(beacon)
    }

    /// 通过设备名称过滤设备，这个时候肯定开启了rssi
    private func filterBeaconWithSearchMac(_ beacon: MKBXACBaseBeacon) {
        if beacon.frameType == .productionTest {
            //如果是设备信息帧
            guard let tempBeacon = beacon as? MKBXACProductionTestBeacon else { return }
            if tempBeacon.macAddress.uppercased().contains((buttonModel.searchMac ?? "").uppercased()) {
                //如果设备名称包含搜索条件，则加入
                processBeacon(beacon)
            }
            return
        }
        //如果不是设备信息帧，则判断对应的有没有设备信息帧在当前数据源，如果没有直接舍弃，如果存在，则加入
        guard let peripheral = beacon.peripheral else { return }
        let identy = peripheral.identifier.uuidString
        guard let existModel = dataList.first(where: { $0.identifier == identy }) else { return }
        MKBXACScanPageAdopter.updateInfoCellModel(existModel, beaconData: beacon)
        needRefreshList()
    }

    private func processBeacon(_ beacon: MKBXACBaseBeacon) {
        // 获取 identifier
        guard let peripheral = beacon.peripheral else { return }
        let identy = peripheral.identifier.uuidString

        var existModel: MKBXACScanInfoCellModel?

        // 1. 判断是否是 Quuppa 设备
        let isQuuppaBeacon = beacon is MKBXACQuuppaBeacon
        let macAddress = isQuuppaBeacon ? ((beacon as? MKBXACQuuppaBeacon)?.macAddress ?? "") : ""

        for model in dataList {
            // 2. 如果是 Quuppa 且当前有 MAC 地址，优先用 MAC 匹配
            if isQuuppaBeacon && !macAddress.isEmpty {
                if model.macAddress == macAddress {
                    existModel = model
                    break
                }
            }

            // 3. 兜底逻辑（非 Quuppa 或者 MAC 匹配不上时），使用原有的 identifier 匹配
            if model.identifier == identy {
                existModel = model
                break
            }
        }

        // 4. 存在则更新
        if let existModel = existModel {
            MKBXACScanPageAdopter.updateInfoCellModel(existModel, beaconData: beacon)
            needRefreshList()
            return
        }

        // 5. 不存在则新增
        let deviceModel = MKBXACScanPageAdopter.parseBaseBeaconToInfoModel(beacon)
        dataList.append(deviceModel)
        needRefreshList()
    }

    // MARK: - 连接部分
    private func connectPeripheral(_ peripheral: CBPeripheral) {
        //停止扫描
        refreshIcon.layer.removeAnimation(forKey: "mk_refreshAnimationKey")
        MKBXACCentralManager.shared.stopScan()
        scanTimer?.cancel()
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        MKBXACCentralManager.shared.readNeedPassword(peripheral: peripheral, sucBlock: { [weak self] result in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            if (result["state"] as? String) == "00" {
                //免密登录
                self.connectDeviceWithoutPassword(peripheral)
                return
            }
            self.connectDeviceWithPassword(peripheral)
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self?.connectFailed()
        })
    }

    private func connectDeviceWithPassword(_ peripheral: CBPeripheral) {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            guard let self = self else { return }
            self.refreshButton.isSelected = false
            self.refreshButtonPressed()
        })
        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.startConnectPeripheral(peripheral, needPassword: true)
        })
        let localPassword = UserDefaults.standard.string(forKey: localPasswordKey) ?? ""
        asciiText = localPassword
        let textField = MKSwiftAlertViewTextField(
            textValue: localPassword,
            placeholder: "No more than 16 characters.",
            textFieldType: .normal,
            maxLength: 16,
            handler: { [weak self] text in
                self?.asciiText = text
            }
        )
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.addTextField(textField)
        alertView.showAlert(title: "Enter password",
                            message: "Please enter connection password.",
                            notificationName: "mk_bxa_needDismissAlert")
    }

    private func connectDeviceWithoutPassword(_ peripheral: CBPeripheral) {
        startConnectPeripheral(peripheral, needPassword: false)
    }

    private func startConnectPeripheral(_ peripheral: CBPeripheral, needPassword: Bool) {
        if needPassword {
            if asciiText.isEmpty {
                view.showCentralToast("Password cannot be empty.")
                return
            }
            if asciiText.count > 16 {
                view.showCentralToast("No more than 16 characters.")
                return
            }
        }
        MKSwiftHudManager.shared.showHUD(with: "Connecting...", in: view, isPenetration: false)
        MKBXACConnectManager.shared.connectDevice(
            peripheral: peripheral,
            password: needPassword ? asciiText : "",
            sucBlock: { [weak self] in
                guard let self = self else { return }
                if !self.asciiText.isEmpty && self.asciiText.count <= 16 {
                    UserDefaults.standard.set(self.asciiText, forKey: self.localPasswordKey)
                }
                MKSwiftHudManager.shared.hide()
                self.perform(#selector(self.pushTabBarPage), with: nil, afterDelay: 0.6)
            },
            failedBlock: { [weak self] error in
                MKSwiftHudManager.shared.hide()
                self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
                self?.connectFailed()
            }
        )
    }

    @objc private func pushTabBarPage() {
        let vc = MKBXACTabBarController()
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true) { [weak self] in
            vc.bxaDelegate = self
        }
    }

    private func connectFailed() {
        refreshButton.isSelected = false
        refreshButtonPressed()
    }

    // MARK: -
    private func startRefresh() {
        searchButton.dataModel = buttonModel
        runloopObserver()
        MKBXACCentralManager.shared.delegate = self

        let firstInstall = UserDefaults.standard.object(forKey: "mk_bxa_firstInstall") as? NSNumber
        var afterTime: TimeInterval = 0.5
        if firstInstall == nil {
            //第一次安装
            UserDefaults.standard.set(false, forKey: "mk_bxa_firstInstall")
            afterTime = 3.5
        }
        perform(#selector(refreshButtonPressed), with: nil, afterDelay: afterTime)
    }

    // MARK: - private method
    private func showAuthorizationAlert() {
        let alertController = UIAlertController(
            title: "",
            message: "This function requires Bluetooth authorization, please enable MK Tag permission in Settings-Privacy-Bluetooth.",
            preferredStyle: .alert
        )
        alertController.addAction(UIAlertAction(title: "OK", style: .default))
        present(alertController, animated: true)
    }

    private func showBLEDisable() {
        let alertController = UIAlertController(
            title: "",
            message: "The current system of bluetooth is not available!",
            preferredStyle: .alert
        )
        alertController.addAction(UIAlertAction(title: "OK", style: .default))
        present(alertController, animated: true)
    }

    // MARK: - UI
    private func loadSubViews() {
        view.backgroundColor = MKColor.rgb(237, 243, 250)
        leftButton.isHidden = true
        rightButton.setImage(bxaImage("bxa_scanRightAboutIcon.png"), for: .normal)
        defaultTitle = "DEVICE(0)"

        let topView = UIView()
        topView.backgroundColor = MKColor.rgb(237, 243, 250)
        view.addSubview(topView)
        topView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.height.equalTo(searchButtonHeight + 2 * 15)
        }

        refreshButton.addSubview(refreshIcon)
        topView.addSubview(refreshButton)
        refreshIcon.snp.makeConstraints { make in
            make.centerX.equalTo(refreshButton)
            make.centerY.equalTo(refreshButton)
            make.width.equalTo(22)
            make.height.equalTo(22)
        }
        refreshButton.snp.makeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(40)
            make.top.equalTo(15)
            make.height.equalTo(40)
        }
        topView.addSubview(searchButton)
        searchButton.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(refreshButton.snp.left).offset(-10)
            make.top.equalTo(15)
            make.height.equalTo(searchButtonHeight)
        }

        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.equalTo(10)
            make.right.equalTo(-10)
            make.top.equalTo(topView.snp.bottom)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 5))
        }
    }
}

extension MKBXACScanController: UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let model = dataList[section]
        return model.advertiseList.count + 1
    }

    public func tableView(_ tableView: UITableView,
                          cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 0 {
            //第一个row固定为设备信息帧
            let cell = MKBXACScanDetialCell.initCellWithTableView(tableView)
            cell.dataModel = dataList[indexPath.section]
            cell.delegate = self
            return cell
        }
        let model = dataList[indexPath.section]
        return MKBXACScanPageAdopter.loadCellWithTableView(
            tableView,
            dataModel: model.advertiseList[indexPath.row - 1]
        )
    }
}

extension MKBXACScanController: UITableViewDelegate {
    public func tableView(_ tableView: UITableView,
                          heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.row == 0 { return headerViewHeight }
        let model = dataList[indexPath.section]
        return MKBXACScanPageAdopter.loadCellHeightWithDataModel(
            model.advertiseList[indexPath.row - 1]
        )
    }

    public func tableView(_ tableView: UITableView,
                          heightForHeaderInSection section: Int) -> CGFloat {
        section == 0 ? 0 : 5
    }

    public func tableView(_ tableView: UITableView,
                          viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        let sectionData = MKSwiftTableSectionLineHeaderModel()
        sectionData.contentColor = MKColor.rgb(237, 243, 250)
        headerView.headerModel = sectionData
        return headerView
    }
}

extension MKBXACScanController: @MainActor MKSwiftBXScanSearchButtonDelegate {
    public func mk_bx_scanSearchButtonMethod() {
        MKBXACScanFilterView.showSearchMac(
            buttonModel.searchMac,
            rssi: buttonModel.searchRssi,
            searchBlock: { [weak self] searchMac, searchRssi in
                guard let self = self else { return }
                self.buttonModel.searchRssi = searchRssi
                self.buttonModel.searchMac = searchMac
                self.searchButton.dataModel = self.buttonModel

                self.refreshButton.isSelected = false
                self.refreshButtonPressed()
            }
        )
    }

    public func mk_bx_scanSearchButtonClearMethod() {
        buttonModel.searchRssi = -100
        buttonModel.searchMac = ""
        buttonModel.searchName = ""
        refreshButton.isSelected = false
        refreshButtonPressed()
    }
}

extension MKBXACScanController: @MainActor MKBXACCentralManagerScanDelegate {
    public func mk_bxa_receiveBeacon(_ beacon: MKBXACBaseBeacon) {
        updateDataWithBeacon(beacon)
    }

    public func mk_bxa_stopScan() {
        //如果是左上角在动画，则停止动画
        if refreshButton.isSelected {
            refreshIcon.layer.removeAnimation(forKey: "mk_refreshAnimationKey")
            refreshButton.isSelected = false
        }
    }
}

extension MKBXACScanController: @MainActor MKBXACScanDetialCellDelegate {
    public func mk_bxa_connectPeripheral(_ peripheral: CBPeripheral) {
        connectPeripheral(peripheral)
    }
}

extension MKBXACScanController: @MainActor MKBXACTabBarControllerDelegate {
    public func mk_bxa_needResetScanDelegate(_ need: Bool) {
        if need {
            MKBXACCentralManager.shared.delegate = self
        }
        perform(#selector(startScanDevice), with: nil, afterDelay: need ? 1 : 0.1)
    }
}
