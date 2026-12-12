import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXACScanParamInfoCellModel: MKBXACScanFrameModel {
    public var advChannel = "N/A"
    public var advInterval = "N/A"
    public var txPower = "N/A"

    public override init() {
        super.init()
    }
}

public final class MKBXACScanParamInfoCell: MKSwiftBaseCell {

    public var dataModel: MKBXACScanParamInfoCellModel? {
        didSet { updateContent() }
    }

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBXACScanParamInfoCell {
        let identifier = "MKBXACScanParamInfoCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXACScanParamInfoCell {
            return cell
        }
        return MKBXACScanParamInfoCell(style: .default, reuseIdentifier: identifier)
    }

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(15)
        label.text = "Parameter info"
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

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(advChannelLabel)
        contentView.addSubview(advChannelValueLabel)
        contentView.addSubview(advIntervalLabel)
        contentView.addSubview(advIntervalValueLabel)
        contentView.addSubview(txPowerLabel)
        contentView.addSubview(txPowerValueLabel)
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
    }

    private func updateContent() {
        guard let model = dataModel else { return }
        advChannelValueLabel.text = model.advChannel
        advIntervalValueLabel.text = model.advInterval
        txPowerValueLabel.text = model.txPower
    }

    private func createLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.rgb(184, 184, 184)
        label.textAlignment = .left
        label.font = MKFont.font(10)
        return label
    }
}
