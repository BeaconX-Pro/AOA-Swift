import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXACScanQuuppaCellModel: MKBXACScanFrameModel {
    public var devType = "N/A"

    public override init() {
        super.init()
    }
}

public final class MKBXACScanQuuppaCell: MKSwiftBaseCell {

    public var dataModel: MKBXACScanQuuppaCellModel? {
        didSet { updateContent() }
    }

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBXACScanQuuppaCell {
        let identifier = "MKBXACScanQuuppaCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXACScanQuuppaCell {
            return cell
        }
        return MKBXACScanQuuppaCell(style: .default, reuseIdentifier: identifier)
    }

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(15)
        label.text = "Device info"
        return label
    }()

    private lazy var devTypeLabel: UILabel = {
        let label = createLabel()
        label.text = "Dev Type"
        return label
    }()
    private lazy var devTypeValueLabel = createLabel()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(devTypeLabel)
        contentView.addSubview(devTypeValueLabel)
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
        devTypeLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel)
            make.right.equalTo(contentView.snp.centerX).offset(-2)
            make.top.equalTo(msgLabel.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        devTypeValueLabel.snp.remakeConstraints { make in
            make.left.equalTo(contentView.snp.centerX)
            make.right.equalTo(-15)
            make.centerY.equalTo(devTypeLabel)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    private func updateContent() {
        guard let model = dataModel else { return }
        devTypeValueLabel.text = "0x" + model.devType
    }

    private func createLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.rgb(184, 184, 184)
        label.textAlignment = .left
        label.font = MKFont.font(10)
        return label
    }
}
