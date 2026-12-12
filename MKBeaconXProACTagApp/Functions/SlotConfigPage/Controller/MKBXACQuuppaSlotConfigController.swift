import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXACQuuppaSlotConfigController: MKSwiftBaseViewController {
    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        return tableView
    }()

    private var section0List: [MKBXACQuuppaSlotConfigAdvCellModel] = []
    private var section1List: [MKBXACQuuppaSlotConfigAdvCellModel] = []
    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []
    private lazy var dataModel = MKBXACQuuppaSlotConfigModel()

    deinit { NSLog("MKBXACQuuppaSlotConfigController销毁") }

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
        let advModel1 = section0List[0]
        advModel1.advInterval = dataModel.advInterval1
        advModel1.advTxPower = dataModel.advTxPower1

        let advModel2 = section1List[0]
        advModel2.advInterval = dataModel.advInterval2
        advModel2.advTxPower = dataModel.advTxPower2

        tableView.reloadData()
    }

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        headerList = (0..<2).map { _ in MKSwiftTableSectionLineHeaderModel() }
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKBXACQuuppaSlotConfigAdvCellModel()
        cellModel.index = 0
        cellModel.msg = "Adv parameters (2402MHz)"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKBXACQuuppaSlotConfigAdvCellModel()
        cellModel.index = 1
        cellModel.msg = "Adv parameters (2481MHz)"
        section1List.append(cellModel)
    }

    private func loadSection0Cell(_ row: Int) -> UITableViewCell {
        let cell = MKBXACQuuppaSlotConfigAdvCell.initCellWithTableView(tableView)
        cell.dataModel = section0List[row]
        cell.delegate = self
        return cell
    }

    private func loadSection1Cell(_ row: Int) -> UITableViewCell {
        let cell = MKBXACQuuppaSlotConfigAdvCell.initCellWithTableView(tableView)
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

extension MKBXACQuuppaSlotConfigController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int { headerList.count }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return section1List.count }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 { return 130 }
        if indexPath.section == 1 { return 130 }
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

extension MKBXACQuuppaSlotConfigController: @MainActor MKBXACQuuppaSlotConfigAdvCellDelegate {
    public func bxa_quuppaSlotConfigAdvCell_intervalChanged(_ index: Int, interval: Int) {
        if index == 0 {
            // AQ1(2402MHz)
            dataModel.advInterval1 = interval
            let cellModel = section0List[0]
            cellModel.advInterval = interval
            return
        }
        if index == 1 {
            // AQ2(2481MHz)
            dataModel.advInterval2 = interval
            let cellModel = section1List[0]
            cellModel.advInterval = interval
            return
        }
    }

    public func bxa_quuppaSlotConfigAdvCell_txPowerChanged(_ index: Int, txPower: Int) {
        if index == 0 {
            // AQ1(2402MHz)
            dataModel.advTxPower1 = txPower
            let cellModel = section0List[0]
            cellModel.advTxPower = txPower
            return
        }
        if index == 1 {
            // AQ2(2481MHz)
            dataModel.advTxPower2 = txPower
            let cellModel = section1List[0]
            cellModel.advTxPower = txPower
            return
        }
    }
}
