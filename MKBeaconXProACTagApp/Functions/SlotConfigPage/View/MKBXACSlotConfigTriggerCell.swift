import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXACSlotConfigTriggerCellModel: NSObject {
    public var trigger: Bool = false

    /// 0:Single click button   1:Press button twice  2:Press button three times
    public var triggerType: Int = 0

    /*
     0: 10ms
     1: 20ms
     2: 50ms
     3: 100ms
     4: 200ms
     5: 250ms
     6: 500ms
     7: 1000ms
     8: 2000ms
     9: 5000ms
     10: 10000ms
     11: 20000ms
     12: 50000ms
     */
    public var triggerInterval: Int = 0

    public var triggerDuration: String = ""

    /*
     0:-40dBm
     1:-30dBm
     2:-20dBm
     3:-16dBm
     4:-12dBm
     5:-8dBm
     6:-4dBm
     7:0dBm
     8:3dBm
     9:4dBm
     */
    public var triggerTxPower: Int = 0

    public override init() { super.init() }
}

public protocol MKBXACSlotConfigTriggerCellDelegate: AnyObject {
    func bxa_slotConfigTriggerCell_triggerStatusChanged(_ isOn: Bool)
    func bxa_slotConfigTriggerCell_triggerTypeChanged(_ type: Int)
    func bxa_slotConfigTriggerCell_intervalChanged(_ interval: Int)
    func bxa_slotConfigTriggerCell_durationChanged(_ duration: String)
    func bxa_slotConfigTriggerCell_txPowerChanged(_ txPower: Int)
}

public final class MKBXACSlotConfigTriggerCell: MKSwiftBaseCell {
    public var dataModel: MKBXACSlotConfigTriggerCellModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXACSlotConfigTriggerCellDelegate?

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBXACSlotConfigTriggerCell {
        let identifier = "MKBXACSlotConfigTriggerCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXACSlotConfigTriggerCell {
            return cell
        }
        return MKBXACSlotConfigTriggerCell(style: .default, reuseIdentifier: identifier)
    }

    private let triggerTypeList = ["Single click button", "Press button twice", "Press button three times"]
    private let intervalList = ["10", "20", "50", "100", "200", "250", "500",
                                "1000", "2000", "5000", "10000", "20000", "50000"]

    private lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.masksToBounds = true
        view.layer.cornerRadius = 8
        return view
    }()

    private lazy var icon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxaImage("bxa_slotParamsTriggerIcon.png")
        return imageView
    }()

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Trigger"
        return label
    }()

    private lazy var switchButton: UIButton = {
        let button = UIButton(type: .custom)
        button.addTarget(self, action: #selector(switchButtonPressed), for: .touchUpInside)
        return button
    }()

    private lazy var triggerTypeLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Trigger type"
        return label
    }()

    private lazy var typeButton: UIButton = {
        let button = MKSwiftUIAdaptor.createRoundedButton(title: "Single click button",
                                                          target: self,
                                                          action: #selector(typeButtonPressed))
        button.titleLabel?.font = MKFont.font(12)
        return button
    }()

    private lazy var intervalLabel = loadLabel(with: "Adv interval")

    private lazy var intervalUnitLabel = loadLabel(with: "ms")

    private lazy var advDurationLabel = loadLabel(with: "Adv duration")

    private lazy var advDurationUnitLabel = loadLabel(with: "s")

    private lazy var intervalButton: UIButton = {
        let button = MKSwiftUIAdaptor.createRoundedButton(title: "10",
                                                          target: self,
                                                          action: #selector(intervalButtonPressed))
        button.titleLabel?.font = MKFont.font(12)
        return button
    }()

    private lazy var advDurationTextField: MKSwiftTextField = {
        let textField = makeTextField(placeholder: "1~65535", maxLength: 5)
        textField.textChangedBlock = { [weak self] text in
            self?.delegate?.bxa_slotConfigTriggerCell_durationChanged(text)
        }
        return textField
    }()

    private lazy var txPowerLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.attributedText = MKSwiftUIAdaptor.createAttributedString(
            strings: ["Tx power", "   (-40,-30,-20,-16,-12,-8,-4,0,+3,+4)"],
            fonts: [MKFont.font(13), MKFont.font(12)],
            colors: [MKColor.defaultText, UIColor(red: 223 / 255.0, green: 223 / 255.0, blue: 223 / 255.0, alpha: 1)])
        return label
    }()

    private lazy var txPowerSlider: MKSwiftSlider = {
        let slider = MKSwiftSlider()
        slider.maximumValue = 9
        slider.minimumValue = 0
        slider.value = 0
        slider.addTarget(self, action: #selector(txPowerSliderValueChanged), for: .valueChanged)
        return slider
    }()

    private lazy var txPowerValueLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(11)
        return label
    }()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(backView)
        backView.snp.makeConstraints { make in
            make.left.equalTo(5)
            make.right.equalTo(-5)
            make.top.equalTo(5)
            make.bottom.equalTo(-5)
        }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func switchButtonPressed() {
        delegate?.bxa_slotConfigTriggerCell_triggerStatusChanged(!switchButton.isSelected)
    }

    @objc private func typeButtonPressed() {
        let index = triggerTypeList.firstIndex(of: typeButton.titleLabel?.text ?? "") ?? 0
        let pickerView = MKSwiftPickerView()
        pickerView.showPickView(with: triggerTypeList, selectedRow: index) { [weak self] currentRow in
            guard let self else { return }
            self.typeButton.setTitle(self.triggerTypeList[currentRow], for: .normal)
            self.delegate?.bxa_slotConfigTriggerCell_triggerTypeChanged(currentRow)
        }
    }

    @objc private func intervalButtonPressed() {
        let index = intervalList.firstIndex(of: intervalButton.titleLabel?.text ?? "") ?? 0
        let pickerView = MKSwiftPickerView()
        pickerView.showPickView(with: intervalList, selectedRow: index) { [weak self] currentRow in
            guard let self else { return }
            self.intervalButton.setTitle(self.intervalList[currentRow], for: .normal)
            self.delegate?.bxa_slotConfigTriggerCell_intervalChanged(currentRow)
        }
    }

    @objc private func txPowerSliderValueChanged() {
        let value = String(format: "%.f", txPowerSlider.value)
        let txPower = Int(value) ?? 0
        txPowerValueLabel.text = txPowerValueText(txPower)
        delegate?.bxa_slotConfigTriggerCell_txPowerChanged(txPower)
    }

    private func updateContent() {
        guard let dataModel else { return }
        switchButton.isSelected = dataModel.trigger
        let switchIcon = dataModel.trigger ? "bxa_switchSelectedIcon.png" : "bxa_switchUnselectedIcon.png"
        switchButton.setImage(bxaImage(switchIcon), for: .normal)
        intervalButton.setTitle(intervalList[dataModel.triggerInterval], for: .normal)
        advDurationTextField.text = dataModel.triggerDuration
        txPowerSlider.value = Float(dataModel.triggerTxPower)
        txPowerValueLabel.text = txPowerValueText(dataModel.triggerTxPower)
        typeButton.setTitle(triggerTypeList[dataModel.triggerType], for: .normal)
        backView.subviews.forEach { $0.removeFromSuperview() }
        addTopViews()
        guard dataModel.trigger else {
            // 关闭触发
            setupTriggerClose()
            return
        }
        addBottomView()
        setupTriggerOpen()
    }

    private func addTopViews() {
        backView.addSubview(icon)
        backView.addSubview(msgLabel)
        backView.addSubview(switchButton)
    }

    private func addBottomView() {
        backView.addSubview(triggerTypeLabel)
        backView.addSubview(typeButton)

        backView.addSubview(intervalLabel)
        backView.addSubview(intervalButton)
        backView.addSubview(intervalUnitLabel)

        backView.addSubview(advDurationLabel)
        backView.addSubview(advDurationTextField)
        backView.addSubview(advDurationUnitLabel)

        backView.addSubview(txPowerLabel)
        backView.addSubview(txPowerSlider)
        backView.addSubview(txPowerValueLabel)
    }

    private func setupTriggerClose() {
        icon.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.height.equalTo(25)
            make.centerY.equalTo(backView)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(icon.snp.right).offset(10)
            make.width.equalTo(100)
            make.centerY.equalTo(backView)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        switchButton.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(40)
            make.centerY.equalTo(backView)
            make.height.equalTo(30)
        }
    }

    private func setupTriggerOpen() {
        icon.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.height.equalTo(25)
            make.centerY.equalTo(switchButton)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(icon.snp.right).offset(10)
            make.width.equalTo(100)
            make.centerY.equalTo(switchButton)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        switchButton.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(40)
            make.top.equalTo(10)
            make.height.equalTo(30)
        }
        triggerTypeLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(typeButton.snp.left).offset(-15)
            make.centerY.equalTo(typeButton)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        typeButton.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(145)
            make.top.equalTo(switchButton.snp.bottom).offset(15)
            make.height.equalTo(30)
        }
        intervalLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(100)
            make.centerY.equalTo(intervalButton)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        intervalButton.snp.remakeConstraints { make in
            make.right.equalTo(intervalUnitLabel.snp.left).offset(-10)
            make.width.equalTo(60)
            make.top.equalTo(typeButton.snp.bottom).offset(10)
            make.height.equalTo(25)
        }
        intervalUnitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(30)
            make.centerY.equalTo(intervalButton)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        advDurationLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(100)
            make.centerY.equalTo(advDurationTextField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        advDurationTextField.snp.remakeConstraints { make in
            make.right.equalTo(advDurationUnitLabel.snp.left).offset(-10)
            make.width.equalTo(70)
            make.top.equalTo(intervalButton.snp.bottom).offset(10)
            make.height.equalTo(25)
        }
        advDurationUnitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(30)
            make.centerY.equalTo(advDurationTextField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        txPowerLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.top.equalTo(advDurationTextField.snp.bottom).offset(10)
            make.right.equalTo(-15)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        txPowerSlider.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(txPowerValueLabel.snp.left).offset(-5)
            make.top.equalTo(txPowerLabel.snp.bottom).offset(5)
            make.height.equalTo(10)
        }
        txPowerValueLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(60)
            make.centerY.equalTo(txPowerSlider)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    private func txPowerValueText(_ value: Int) -> String {
        switch value {
        case 0: return "-40dBm"
        case 1: return "-30dBm"
        case 2: return "-20dBm"
        case 3: return "-16dBm"
        case 4: return "-12dBm"
        case 5: return "-8dBm"
        case 6: return "-4dBm"
        case 7: return "0dBm"
        case 8: return "3dBm"
        case 9: return "4dBm"
        default: return "-40dBm"
        }
    }

    private func loadLabel(with msg: String) -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(12)
        label.text = msg
        return label
    }

    private func makeTextField(placeholder: String, maxLength: Int) -> MKSwiftTextField {
        let textField = MKSwiftTextField(textFieldType: .realNumberOnly)
        textField.placeholder = placeholder
        textField.maxLength = maxLength
        textField.font = MKFont.font(12)
        textField.textColor = MKColor.defaultText
        textField.layer.masksToBounds = true
        textField.layer.borderWidth = 0.5
        textField.layer.borderColor = MKColor.line.cgColor
        textField.layer.cornerRadius = 6
        return textField
    }
}
