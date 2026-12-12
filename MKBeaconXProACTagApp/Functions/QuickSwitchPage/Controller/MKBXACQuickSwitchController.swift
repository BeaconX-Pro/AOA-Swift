import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI
import MKSwiftBeaconXCustomUI

public final class MKBXACQuickSwitchController: MKSwiftBaseViewController {
    private lazy var collectionView: UICollectionView = {
        let layout = MKBXQuickSwitchCellLayout()
        layout.sectionInset = UIEdgeInsets(top: 11, left: 11, bottom: 0, right: 11)
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = UIColor(red: 246 / 255.0, green: 247 / 255.0, blue: 251 / 255.0, alpha: 1)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.alwaysBounceVertical = true
        collectionView.register(MKBXQuickSwitchCell.self,
                                forCellWithReuseIdentifier: "MKBXQuickSwitchCellIdenty")
        return collectionView
    }()

    private var dataList: [MKBXQuickSwitchCellModel] = []
    private let dataModel = MKBXACQuickSwitchModel()

    deinit {
        NSLog("MKBXACQuickSwitchController销毁")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    private func quickSwitchStatusChanged(_ isOn: Bool, index: Int) {
        switch index {
        case 0:
            //Password verification
            configPasswordVerification(isOn)
        case 1:
            //Trigger LED indicator
            configTriggerLEDIndicator(isOn)
        case 2:
            //Turn off Beacon by button
            configTurnOffByButton(isOn)
        case 3:
            //Reset Beacon by button
            configResetOffByButton(isOn)
        case 4:
            //NFC/Button Trigger ADV
            commandForNFCButtonTriggerAdv(isOn)
        default:
            break
        }
    }

    // MARK: - 设置设备是否免密码登录

    private func configPasswordVerification(_ isOn: Bool) {
        if isOn {
            commandForPasswordVerification(isOn)
            return
        }
        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            self?.collectionView.reloadData()
        }))
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.commandForPasswordVerification(isOn)
        }))
        alertView.showAlert(title: "Warning!",
                            message: "If Password verification is disabled, it will not need password to connect the Beacon.",
                            notificationName: "mk_bxa_needDismissAlert")
    }

    private func commandForPasswordVerification(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXACInterface.bxa_configPasswordVerification(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataList[0].isOn = isOn
            MKBXACConnectManager.shared.needPassword = isOn
            self.view.showCentralToast("Success!")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.collectionView.reloadData()
        })
    }

    // MARK: - Trigger LED indicator

    private func configTriggerLEDIndicator(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXACInterface.bxa_configTriggerLEDIndicatorStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataModel.trigger = isOn
            self.dataList[1].isOn = isOn
            self.view.showCentralToast("Success!")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.collectionView.reloadData()
        })
    }

    // MARK: - 设置按键开关机

    private func configTurnOffByButton(_ isOn: Bool) {
        if isOn {
            commandForTurnOffByButton(isOn)
            return
        }
        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            self?.collectionView.reloadData()
        }))
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.commandForTurnOffByButton(isOn)
        }))
        alertView.showAlert(title: "Warning!",
                            message: "If this function is disabled, you cannot power off the Beacon by button.",
                            notificationName: "mk_bxa_needDismissAlert")
    }

    private func commandForTurnOffByButton(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXACInterface.bxa_configTurnOffByButtonStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataModel.turnOffByButton = isOn
            self.dataList[1].isOn = isOn
            self.view.showCentralToast("Success!")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.collectionView.reloadData()
        })
    }

    // MARK: - 设置按键复位

    private func configResetOffByButton(_ isOn: Bool) {
        if isOn {
            commandForResetByButton(isOn)
            return
        }
        let alertView = MKSwiftAlertView()
        alertView.addAction(MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            self?.collectionView.reloadData()
        }))
        alertView.addAction(MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            self?.commandForResetByButton(isOn)
        }))
        alertView.showAlert(title: "Warning!",
                            message: "If Button reset is disabled, you cannot reset the Beacon by button operation.",
                            notificationName: "mk_bxa_needDismissAlert")
    }

    private func commandForResetByButton(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXACInterface.bxa_configResetByButtonStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataModel.resetByButton = isOn
            self.dataList[2].isOn = isOn
            self.view.showCentralToast("Success!")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.collectionView.reloadData()
        })
    }

    // MARK: - 设置按键触发产测广播开关

    private func commandForNFCButtonTriggerAdv(_ isOn: Bool) {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKBXACInterface.bxa_configNFCButtonTriggerADVStatus(isOn, sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.dataModel.buttonTriggerAdv = isOn
            self.dataList[3].isOn = isOn
            self.view.showCentralToast("Success!")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
            self.collectionView.reloadData()
        })
    }

    // MARK: - 读取数据

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.read(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionData()
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            self?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func loadSectionData() {
        let cellModel1 = MKBXQuickSwitchCellModel()
        cellModel1.index = 0
        cellModel1.titleMsg = "Password verification"
        cellModel1.isOn = dataModel.passwordVerification
        dataList.append(cellModel1)

        if !MKBXACConnectManager.shared.isQuuppa {
            //BXP-A-C
            let cellModel2 = MKBXQuickSwitchCellModel()
            cellModel2.index = 1
            cellModel2.titleMsg = "Trigger LED indicator"
            cellModel2.isOn = dataModel.trigger
            dataList.append(cellModel2)
        } else {
            //Quuppa
            let cellModel2 = MKBXQuickSwitchCellModel()
            cellModel2.index = 2
            cellModel2.titleMsg = "Turn off Beacon by button"
            cellModel2.isOn = dataModel.turnOffByButton
            dataList.append(cellModel2)

            let cellModel3 = MKBXQuickSwitchCellModel()
            cellModel3.index = 3
            cellModel3.titleMsg = "Reset Beacon by button"
            cellModel3.isOn = dataModel.resetByButton
            dataList.append(cellModel3)

            let cellModel4 = MKBXQuickSwitchCellModel()
            cellModel4.index = 4
            cellModel4.titleMsg = "NFC/Button Trigger ADV"
            cellModel4.isOn = dataModel.buttonTriggerAdv
            dataList.append(cellModel4)
        }

        collectionView.reloadData()
    }

    private func loadSubViews() {
        defaultTitle = "Quick switch"
        view.backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

extension MKBXACQuickSwitchController: UICollectionViewDataSource {
    public func numberOfSections(in collectionView: UICollectionView) -> Int {
        1
    }

    public func collectionView(_ collectionView: UICollectionView,
                               numberOfItemsInSection section: Int) -> Int {
        dataList.count
    }

    public func collectionView(_ collectionView: UICollectionView,
                               cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "MKBXQuickSwitchCellIdenty",
            for: indexPath
        ) as! MKBXQuickSwitchCell
        cell.dataModel = dataList[indexPath.row]
        cell.delegate = self
        return cell
    }
}

extension MKBXACQuickSwitchController: UICollectionViewDelegateFlowLayout {
    public func collectionView(_ collectionView: UICollectionView,
                               layout collectionViewLayout: UICollectionViewLayout,
                               sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: (MKScreen.width - 3 * 11) / 2, height: 85)
    }
}

extension MKBXACQuickSwitchController: @MainActor MKBXQuickSwitchCellDelegate {
    public func mk_swift_bx_quickSwitchStatusChanged(_ isOn: Bool, index: Int) {
        quickSwitchStatusChanged(isOn, index: index)
    }
}
