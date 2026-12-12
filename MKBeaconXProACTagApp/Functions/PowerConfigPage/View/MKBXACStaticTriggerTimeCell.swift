import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public final class MKBXACStaticTriggerTimeCellModel: NSObject {
    public var time: String = ""

    public override init() {
        super.init()
    }
}

public protocol MKBXACStaticTriggerTimeCellDelegate: AnyObject {
    func bxa_staticTriggerTimeCell_timeChanged(_ time: String)
}

public final class MKBXACStaticTriggerTimeCell: MKSwiftBaseCell {
    public weak var delegate: MKBXACStaticTriggerTimeCellDelegate?
    public var dataModel: MKBXACStaticTriggerTimeCellModel? {
        didSet { updateContent() }
    }

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(15)
        label.textAlignment = .left
        label.text = "Static trigger time"
        return label
    }()

    private lazy var textField: MKSwiftTextField = {
        let textField = MKSwiftUIAdaptor.createTextField(text: "",
                                                          placeholder: "1~65535",
                                                          textType: .realNumberOnly)
        textField.font = MKFont.font(13)
        textField.maxLength = 5
        textField.textChangedBlock = { [weak self] text in
            guard let self = self else { return }
            self.noteLabel.text = "*After device keep static for \(text) s, it will stop advertising and disable alarm mode to enter into power saving mode until device moves."
            self.setNeedsLayout()
            self.delegate?.bxa_staticTriggerTimeCell_timeChanged(text)
        }
        return textField
    }()

    private lazy var unitLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.font = MKFont.font(13)
        label.textAlignment = .left
        label.text = "s"
        return label
    }()

    private lazy var noteLabel: UILabel = {
        let label = UILabel()
        label.font = MKFont.font(12)
        label.textAlignment = .left
        label.textColor = .red
        label.text = "*After device keep static for 600s, it will stop advertising and disable alarm mode to enter into power saving mode until device moves."
        label.numberOfLines = 0
        return label
    }()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(textField)
        contentView.addSubview(unitLabel)
        contentView.addSubview(noteLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public static func initCellWithTableView(_ tableView: UITableView) -> MKBXACStaticTriggerTimeCell {
        let identifier = "MKBXACStaticTriggerTimeCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXACStaticTriggerTimeCell {
            return cell
        }
        return MKBXACStaticTriggerTimeCell(style: .default, reuseIdentifier: identifier)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(150)
            make.centerY.equalTo(textField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        textField.snp.remakeConstraints { make in
            make.right.equalTo(unitLabel.snp.left).offset(-10)
            make.width.equalTo(70)
            make.top.equalTo(15)
            make.height.equalTo(25)
        }
        unitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(20)
            make.centerY.equalTo(textField)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        let maxSize = CGSize(width: contentView.frame.width - 2 * 15, height: .greatestFiniteMagnitude)
        let size = (noteLabel.text ?? "").size(withFont: noteLabel.font, maxSize: maxSize)
        noteLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(-15)
            make.top.equalTo(textField.snp.bottom).offset(10)
            make.height.equalTo(size.height)
        }
    }

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        textField.text = dataModel.time
        noteLabel.text = "*After device keep static for \(dataModel.time) s, it will stop advertising and disable alarm mode to enter into power saving mode until device moves."
        setNeedsLayout()
    }
}
