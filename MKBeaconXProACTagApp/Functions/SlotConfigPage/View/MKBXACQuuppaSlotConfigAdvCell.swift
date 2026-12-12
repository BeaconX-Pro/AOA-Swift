import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXACQuuppaSlotConfigAdvCellModel: NSObject {
    public var index: Int = 0

    public var msg: String = ""

    /*
     0: 10ms
     1: 20ms
     2: 50ms
     3: 100ms
     4: 200ms
     5: 250ms
     6: 333ms
     7: 500ms
     8: 1000ms
     9: 2000ms
     10: 5000ms
     11: 10000ms
     12: 20000ms
     13: 50000ms
     */
    public var advInterval: Int = 0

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
    public var advTxPower: Int = 0

    public override init() { super.init() }
}

public protocol MKBXACQuuppaSlotConfigAdvCellDelegate: AnyObject {
    func bxa_quuppaSlotConfigAdvCell_intervalChanged(_ index: Int, interval: Int)
    func bxa_quuppaSlotConfigAdvCell_txPowerChanged(_ index: Int, txPower: Int)
}

public final class MKBXACQuuppaSlotConfigAdvCell: MKSwiftBaseCell {
    public var dataModel: MKBXACQuuppaSlotConfigAdvCellModel? {
        didSet { updateContent() }
    }
    public weak var delegate: MKBXACQuuppaSlotConfigAdvCellDelegate?

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBXACQuuppaSlotConfigAdvCell {
        let identifier = "MKBXACQuuppaSlotConfigAdvCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXACQuuppaSlotConfigAdvCell {
            return cell
        }
        return MKBXACQuuppaSlotConfigAdvCell(style: .default, reuseIdentifier: identifier)
    }

    private let intervalList = ["10", "20", "50", "100", "200", "250", "333", "500",
                                "1000", "2000", "5000", "10000", "20000", "50000"]

    private lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.masksToBounds = true
        view.layer.cornerRadius = 8
        return view
    }()

    private lazy var leftIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxaImage("bxa_slot_baseParams.png")
        return imageView
    }()

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Adv Parameters"
        return label
    }()

    private lazy var intervalLabel = loadLabel(with: "Adv interval")

    private lazy var intervalUnitLabel = loadLabel(with: "ms")

    private lazy var intervalButton: UIButton = {
        let button = MKSwiftUIAdaptor.createRoundedButton(title: "10",
                                                          target: self,
                                                          action: #selector(intervalButtonPressed))
        button.titleLabel?.font = MKFont.font(12)
        return button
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

        backView.addSubview(leftIcon)
        backView.addSubview(msgLabel)

        backView.addSubview(intervalLabel)
        backView.addSubview(intervalButton)
        backView.addSubview(intervalUnitLabel)

        backView.addSubview(txPowerLabel)
        backView.addSubview(txPowerSlider)
        backView.addSubview(txPowerValueLabel)

        setupConstraints()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func intervalButtonPressed() {
        let index = intervalList.firstIndex(of: intervalButton.titleLabel?.text ?? "") ?? 0
        let pickerView = MKSwiftPickerView()
        pickerView.showPickView(with: intervalList, selectedRow: index) { [weak self] currentRow in
            guard let self else { return }
            self.intervalButton.setTitle(self.intervalList[currentRow], for: .normal)
            self.delegate?.bxa_quuppaSlotConfigAdvCell_intervalChanged(self.dataModel?.index ?? 0,
                                                                      interval: currentRow)
        }
    }

    @objc private func txPowerSliderValueChanged() {
        let value = String(format: "%.f", txPowerSlider.value)
        let txPower = Int(value) ?? 0
        txPowerValueLabel.text = txPowerValueText(txPower)
        delegate?.bxa_quuppaSlotConfigAdvCell_txPowerChanged(dataModel?.index ?? 0, txPower: txPower)
    }

    private func updateContent() {
        guard let dataModel else { return }
        msgLabel.text = dataModel.msg
        intervalButton.setTitle(intervalList[dataModel.advInterval], for: .normal)
        txPowerSlider.value = Float(dataModel.advTxPower)
        txPowerValueLabel.text = txPowerValueText(dataModel.advTxPower)
    }

    private func setupConstraints() {
        backView.snp.makeConstraints { make in
            make.left.equalTo(5)
            make.right.equalTo(-5)
            make.top.equalTo(5)
            make.bottom.equalTo(-5)
        }
        leftIcon.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.width.height.equalTo(22)
            make.top.equalTo(10)
        }
        msgLabel.snp.makeConstraints { make in
            make.left.equalTo(leftIcon.snp.right).offset(15)
            make.right.equalTo(-15)
            make.centerY.equalTo(leftIcon)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        intervalLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(100)
            make.centerY.equalTo(intervalButton)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        intervalButton.snp.makeConstraints { make in
            make.right.equalTo(intervalUnitLabel.snp.left).offset(-10)
            make.width.equalTo(60)
            make.top.equalTo(leftIcon.snp.bottom).offset(10)
            make.height.equalTo(25)
        }
        intervalUnitLabel.snp.makeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(30)
            make.centerY.equalTo(intervalButton)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        txPowerLabel.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.top.equalTo(intervalButton.snp.bottom).offset(10)
            make.right.equalTo(-15)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        txPowerSlider.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(txPowerValueLabel.snp.left).offset(-5)
            make.top.equalTo(txPowerLabel.snp.bottom).offset(5)
            make.height.equalTo(10)
        }
        txPowerValueLabel.snp.makeConstraints { make in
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
}
