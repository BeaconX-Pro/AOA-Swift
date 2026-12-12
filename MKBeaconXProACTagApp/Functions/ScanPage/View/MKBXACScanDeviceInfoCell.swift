import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXACScanDeviceInfoCellModel: MKBXACScanFrameModel {
    public var advChannel = "N/A"
    public var advInterval = "N/A"
    public var txPower = "N/A"
    public var alarmStatus = "N/A"
    public var alarmCount = "N/A"
    public var temperature = "N/A"

    public override init() {
        super.init()
    }
}

public final class MKBXACScanDeviceInfoCell: MKSwiftBaseCell {

    public var dataModel: MKBXACScanDeviceInfoCellModel? {
        didSet { updateContent() }
    }

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBXACScanDeviceInfoCell {
        let identifier = "MKBXACScanDeviceInfoCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXACScanDeviceInfoCell {
            return cell
        }
        return MKBXACScanDeviceInfoCell(style: .default, reuseIdentifier: identifier)
    }

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(15)
        label.text = "Device info"
        return label
    }()

    private lazy var advChannelLabel: UILabel = {
        let label = createLabel()
        label.text = "Adv channel"
        return label
    }()
    private lazy var advChannelValueLabel = createLabel()

    private lazy var advIntervalLabel: UILabel = {
        let label = createLabel()
        label.text = "Adv interval"
        return label
    }()
    private lazy var advIntervalValueLabel = createLabel()

    private lazy var txPowerLabel: UILabel = {
        let label = createLabel()
        label.text = "Tx Power"
        return label
    }()
    private lazy var txPowerValueLabel = createLabel()

    private lazy var alarmStatusLabel: UILabel = {
        let label = createLabel()
        label.text = "Alarm status"
        return label
    }()
    private lazy var alarmStatusValueLabel = createLabel()

    private lazy var alarmCountLabel: UILabel = {
        let label = createLabel()
        label.text = "Alarm count"
        return label
    }()
    private lazy var alarmCountValueLabel = createLabel()

    private lazy var temperatureLabel: UILabel = {
        let label = createLabel()
        label.text = "Chip temperature"
        return label
    }()
    private lazy var temperatureValueLabel = createLabel()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(advChannelLabel)
        contentView.addSubview(advChannelValueLabel)
        contentView.addSubview(advIntervalLabel)
        contentView.addSubview(advIntervalValueLabel)
        contentView.addSubview(txPowerLabel)
        contentView.addSubview(txPowerValueLabel)
        contentView.addSubview(alarmStatusLabel)
        contentView.addSubview(alarmStatusValueLabel)
        contentView.addSubview(alarmCountLabel)
        contentView.addSubview(alarmCountValueLabel)
        contentView.addSubview(temperatureLabel)
        contentView.addSubview(temperatureValueLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(22)
            make.right.equalTo(-10)
            make.top.equalTo(10)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        advChannelLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel)
            make.right.equalTo(contentView.snp.centerX).offset(-2)
            make.top.equalTo(msgLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        advChannelValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX)
            make.right.equalTo(-15)
            make.centerY.equalTo(advChannelLabel)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        advIntervalLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel)
            make.right.equalTo(contentView.snp.centerX).offset(-2)
            make.top.equalTo(advChannelLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        advIntervalValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX)
            make.right.equalTo(-15)
            make.centerY.equalTo(advIntervalLabel)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        txPowerLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel)
            make.right.equalTo(contentView.snp.centerX).offset(-2)
            make.top.equalTo(advIntervalLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        txPowerValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX)
            make.right.equalTo(-15)
            make.centerY.equalTo(txPowerLabel)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        alarmStatusLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel)
            make.right.equalTo(contentView.snp.centerX).offset(-2)
            make.top.equalTo(txPowerLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        alarmStatusValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX)
            make.right.equalTo(-15)
            make.centerY.equalTo(alarmStatusLabel)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        alarmCountLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel)
            make.right.equalTo(contentView.snp.centerX).offset(-2)
            make.top.equalTo(alarmStatusLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        alarmCountValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX)
            make.right.equalTo(-15)
            make.centerY.equalTo(alarmCountLabel)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        temperatureLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel)
            make.right.equalTo(contentView.snp.centerX).offset(-2)
            make.top.equalTo(alarmCountLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        temperatureValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX)
            make.right.equalTo(-15)
            make.centerY.equalTo(temperatureLabel)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    private func updateContent() {
        guard let model = dataModel else { return }
        advChannelValueLabel.text = model.advChannel
        advIntervalValueLabel.text = model.advInterval
        txPowerValueLabel.text = model.txPower
        alarmStatusValueLabel.text = model.alarmStatus
        alarmCountValueLabel.text = model.alarmCount
        temperatureValueLabel.text = model.temperature
    }

    private func createLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.rgb(184, 184, 184)
        label.textAlignment = .left
        label.font = MKFont.font(10)
        return label
    }
}
