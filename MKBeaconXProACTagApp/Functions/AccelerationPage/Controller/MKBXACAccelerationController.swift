import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXACAccelerationController: MKSwiftBaseViewController {
    private lazy var headerView: MKBXACAccelerationHeaderView = {
        let headerView = MKBXACAccelerationHeaderView(frame: CGRect(x: 0, y: 0,
                                                                    width: MKScreen.width,
                                                                    height: 85))
        headerView.delegate = self
        return headerView
    }()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        tableView.delegate = self
        tableView.dataSource = self
        tableView.tableHeaderView = headerView
        return tableView
    }()

    private var dataList: [MKBXACAccelerationParamsCellModel] = []
    private let dataModel = MKBXACAccelerationModel()
    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    deinit {
        NSLog("MKBXACAccelerationController销毁")
        MKBXACCentralManager.shared.notifyThreeAxisData(false)
        NotificationCenter.default.removeObserver(self)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(receiveAxisDatas(_:)),
                                               name: .mk_bxa_receiveThreeAxisData,
                                               object: nil)
    }

    public override func rightButtonMethod() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.configData(sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func readDataFromDevice() {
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

    private func loadSectionDatas() {
        loadSection0Datas()
        headerList = (0..<1).map { _ in MKSwiftTableSectionLineHeaderModel() }
        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKBXACAccelerationParamsCellModel()
        cellModel.threshold = dataModel.threshold
        dataList.append(cellModel)
    }

    private func loadSubViews() {
        defaultTitle = "3-axis accelerometer"
        rightButton.setImage(bxaImage("bxa_slotSaveIcon.png"), for: .normal)
        view.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.equalTo(5)
            make.right.equalTo(-5)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    @objc private func receiveAxisDatas(_ note: Notification) {
        guard let dictionary = note.userInfo as? [String: Any] else { return }
        headerView.updateDataWithXData(dictionary["xData"] as? String ?? "",
                                        yData: dictionary["yData"] as? String ?? "",
                                        zData: dictionary["zData"] as? String ?? "")
    }
}

extension MKBXACAccelerationController: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return dataList.count }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 { return 80 }
        return 0
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        20
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard section < headerList.count else { return nil }
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView,
                          cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKBXACAccelerationParamsCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        cell.delegate = self
        return cell
    }
}

extension MKBXACAccelerationController: @MainActor MKBXACAccelerationHeaderViewDelegate {
    public func bxa_updateThreeAxisNotifyStatus(_ notify: Bool) {
        MKBXACCentralManager.shared.notifyThreeAxisData(notify)
    }
}

extension MKBXACAccelerationController: @MainActor MKBXACAccelerationParamsCellDelegate {
    public func bxa_accelerationMotionThresholdChanged(_ threshold: String) {
        dataModel.threshold = threshold
        dataList[0].threshold = threshold
    }
}
