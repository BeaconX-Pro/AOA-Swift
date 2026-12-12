import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXACAccelerationParamsCellModel: NSObject {
    public var threshold: String = ""

    public override init() {
        super.init()
    }
}

public protocol MKBXACAccelerationParamsCellDelegate: AnyObject {
    /// 用户改变了Motion threshold
    func bxa_accelerationMotionThresholdChanged(_ threshold: String)
}

public final class MKBXACAccelerationParamsCell: MKSwiftBaseCell {
    public weak var delegate: MKBXACAccelerationParamsCellDelegate?
    public var dataModel: MKBXACAccelerationParamsCellModel? {
        didSet { updateContent() }
    }

    private lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.masksToBounds = true
        view.layer.cornerRadius = 8
        return view
    }()

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        label.text = "Sensor parameters"
        return label
    }()

    private lazy var thresholdLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .left
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(13)
        label.text = "Motion threshold"
        return label
    }()

    private lazy var textField: MKSwiftTextField = {
        let textField = MKSwiftUIAdaptor.createTextField(text: "",
                                                          placeholder: "1~255",
                                                          textType: .realNumberOnly)
        textField.maxLength = 3
        textField.textChangedBlock = { [weak self] text in
            self?.delegate?.bxa_accelerationMotionThresholdChanged(text)
        }
        return textField
    }()

    private lazy var thresholdUnitLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(12)
        label.textAlignment = .left
        label.text = "x16mg"
        return label
    }()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(backView)
        backView.addSubview(msgLabel)
        backView.addSubview(thresholdLabel)
        backView.addSubview(textField)
        backView.addSubview(thresholdUnitLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public static func initCellWithTableView(_ tableView: UITableView) -> MKBXACAccelerationParamsCell {
        let identifier = "MKBXACAccelerationParamsCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXACAccelerationParamsCell {
            return cell
        }
        return MKBXACAccelerationParamsCell(style: .default, reuseIdentifier: identifier)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        backView.snp.remakeConstraints { make in
            make.edges.equalTo(contentView)
        }
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(5)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        thresholdLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(120)
            make.centerY.equalTo(textField)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
        textField.snp.remakeConstraints { make in
            make.right.equalTo(thresholdUnitLabel.snp.left).offset(-5)
            make.width.equalTo(50)
            make.top.equalTo(msgLabel.snp.bottom).offset(15)
            make.height.equalTo(25)
        }
        thresholdUnitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(70)
            make.centerY.equalTo(textField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        textField.text = dataModel.threshold
    }
}
