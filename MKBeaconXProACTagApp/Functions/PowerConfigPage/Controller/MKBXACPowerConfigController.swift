import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXACPowerConfigController: MKSwiftBaseViewController {
    private lazy var tableView: MKSwiftBaseTableView = {
        let view = MKSwiftBaseTableView(frame: .zero, style: .plain)
        view.delegate = self
        view.dataSource = self
        view.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        return view
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []
    private var section1List: [MKBXACStaticTriggerTimeCellModel] = []
    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []
    private let dataModel = MKBXACPowerConfigModel()

    deinit {
        NSLog("MKBXACPowerConfigController销毁")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDatasFromDevice()
    }

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    private func readDatasFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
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

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        headerList = (0..<2).map { _ in MKSwiftTableSectionLineHeaderModel() }
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Power saving mode"
        cellModel.isOn = dataModel.isOn
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKBXACStaticTriggerTimeCellModel()
        cellModel.time = dataModel.time
        section1List.append(cellModel)
    }

    private func loadSubViews() {
        defaultTitle = "Power saving configuration"
        rightButton.setImage(bxaImage("bxa_slotSaveIcon.png"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

extension MKBXACPowerConfigController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return dataModel.isOn ? section1List.count : 0 }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 1 { return 105 }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 { return 10 }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard section < headerList.count else { return nil }
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView,
                          cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKBXACStaticTriggerTimeCell.initCellWithTableView(tableView)
        cell.dataModel = section1List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

extension MKBXACPowerConfigController: @MainActor MKSwiftTextSwitchCellDelegate {
    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        guard index == 0 else { return }
        //Power saving mode
        dataModel.isOn = isOn
        section0List[0].isOn = isOn
        tableView.mk_reloadSection(1, with: .none)
    }
}

extension MKBXACPowerConfigController: @MainActor MKBXACStaticTriggerTimeCellDelegate {
    public func bxa_staticTriggerTimeCell_timeChanged(_ time: String) {
        //Static trigger time
        dataModel.time = time
        section1List[0].time = time
    }
}
