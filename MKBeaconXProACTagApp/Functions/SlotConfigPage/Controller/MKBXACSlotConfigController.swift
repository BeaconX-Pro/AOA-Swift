import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXACSlotConfigController: MKSwiftBaseViewController {
    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        return tableView
    }()

    private var section0List: [MKBXACSlotConfigAdvCellModel] = []
    private var section1List: [MKBXACSlotConfigTriggerCellModel] = []
    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []
    private lazy var dataModel = MKBXACSlotConfigModel()

    deinit { NSLog("MKBXACSlotConfigController销毁") }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // 本页面禁止右划退出手势
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        readDatasFromDevice()
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()
    }

    public override func leftButtonMethod() {
        NotificationCenter.default.post(
            name: Notification.Name("mk_bxa_popToRootViewControllerNotification"),
            object: nil
        )
    }

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateValues()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.configData(sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateValues() {
        let advModel = section0List[0]
        advModel.advChannel = dataModel.advChannel
        advModel.advInterval = dataModel.advInterval
        advModel.advDuration = dataModel.advDuration
        advModel.standbyDuration = dataModel.standbyDuration
        advModel.advTxPower = dataModel.advTxPower

        let triggerModel = section1List[0]
        triggerModel.trigger = dataModel.trigger
        triggerModel.triggerType = dataModel.triggerType
        triggerModel.triggerInterval = dataModel.triggerInterval
        triggerModel.triggerDuration = dataModel.triggerDuration
        triggerModel.triggerTxPower = dataModel.triggerTxPower

        tableView.reloadData()
    }

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        headerList = (0..<2).map { _ in MKSwiftTableSectionLineHeaderModel() }
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKBXACSlotConfigAdvCellModel()
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKBXACSlotConfigTriggerCellModel()
        section1List.append(cellModel)
    }

    private func loadSection0Cell(_ row: Int) -> UITableViewCell {
        let cell = MKBXACSlotConfigAdvCell.initCellWithTableView(tableView)
        cell.dataModel = section0List[row]
        cell.delegate = self
        return cell
    }

    private func loadSection1Cell(_ row: Int) -> UITableViewCell {
        let cell = MKBXACSlotConfigTriggerCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[row]
        cell.delegate = self
        return cell
    }

    private func loadSubViews() {
        defaultTitle = "ADVERTISEMENT"
        rightButton.setImage(bxaImage("bxa_slotSaveIcon.png"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

extension MKBXACSlotConfigController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int { headerList.count }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return section1List.count }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 { return 250 }
        if indexPath.section == 1 { return dataModel.trigger ? 230 : 44 }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat { 10 }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        header.headerModel = headerList[section]
        return header
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 { return loadSection0Cell(indexPath.row) }
        return loadSection1Cell(indexPath.row)
    }
}

extension MKBXACSlotConfigController: @MainActor MKBXACSlotConfigAdvCellDelegate, @MainActor MKBXACSlotConfigTriggerCellDelegate {
    public func bxa_slotConfigAdvCell_channelChanged(_ channel: Int) {
        dataModel.advChannel = channel
    }

    public func bxa_slotConfigAdvCell_intervalChanged(_ interval: Int) {
        dataModel.advInterval = interval
    }

    public func bxa_slotConfigAdvCell_advDurationChanged(_ duration: String) {
        dataModel.advDuration = duration
    }

    public func bxa_slotConfigAdvCell_standbyDurationChanged(_ duration: String) {
        dataModel.standbyDuration = duration
    }

    public func bxa_slotConfigAdvCell_txPowerChanged(_ txPower: Int) {
        dataModel.advTxPower = txPower
    }

    public func bxa_slotConfigTriggerCell_triggerStatusChanged(_ isOn: Bool) {
        dataModel.trigger = isOn
        let cellModel = section1List[0]
        cellModel.trigger = isOn
        tableView.reloadRows(at: [IndexPath(row: 0, section: 1)], with: .none)
    }

    public func bxa_slotConfigTriggerCell_triggerTypeChanged(_ type: Int) {
        dataModel.triggerType = type
    }

    public func bxa_slotConfigTriggerCell_intervalChanged(_ interval: Int) {
        dataModel.triggerInterval = interval
    }

    public func bxa_slotConfigTriggerCell_durationChanged(_ duration: String) {
        dataModel.triggerDuration = duration
    }

    public func bxa_slotConfigTriggerCell_txPowerChanged(_ txPower: Int) {
        dataModel.triggerTxPower = txPower
    }
}
