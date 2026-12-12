import UIKit
@preconcurrency import CoreBluetooth
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public protocol MKBXACScanDetialCellDelegate: AnyObject {
    func mk_bxa_connectPeripheral(_ peripheral: CBPeripheral)
}

public final class MKBXACScanDetialCell: MKSwiftBaseCell {

    var dataModel: MKBXACScanInfoCellModel? {
        didSet { updateContent() }
    }

    public weak var delegate: MKBXACScanDetialCellDelegate?

    public class func initCellWithTableView(_ tableView: UITableView) -> MKBXACScanDetialCell {
        let identifier = "MKBXACScanDetialCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKBXACScanDetialCell {
            return cell
        }
        return MKBXACScanDetialCell(style: .default, reuseIdentifier: identifier)
    }

    private let offsetX: CGFloat = 15
    private let rssiIconWidth: CGFloat = 22
    private let rssiIconHeight: CGFloat = 11
    private let connectButtonWidth: CGFloat = 80
    private let connectButtonHeight: CGFloat = 30
    private let batteryIconWidth: CGFloat = 25
    private let batteryIconHeight: CGFloat = 25

    /// 信号icon
    private lazy var rssiIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxaImage("bxa_signalIcon.png")
        return imageView
    }()

    /// 信号强度
    private lazy var rssiLabel: UILabel = {
        let label = createLabel(font: MKFont.font(10))
        label.textAlignment = .center
        return label
    }()

    /// 连接按钮
    private lazy var connectButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = MKColor.navBar
        button.setTitle("CONNECT", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = MKFont.font(15)
        button.layer.masksToBounds = true
        button.layer.cornerRadius = 10
        button.addTarget(self, action: #selector(connectButtonPressed), for: .touchUpInside)
        return button
    }()

    /// 电池图标
    private lazy var batteryIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxaImage("bxa_batteryHighest.png")
        return imageView
    }()

    private lazy var batteryLabel: UILabel = {
        let label = createLabel(font: MKFont.font(13))
        label.textAlignment = .center
        return label
    }()

    private lazy var macLabel: UILabel = createLabel(font: MKFont.font(15))

    private lazy var timeLabel: UILabel = {
        let label = createLabel(font: MKFont.font(10))
        label.textAlignment = .center
        return label
    }()

    private lazy var topBackView = UIView()
    private lazy var bottomBackView = UIView()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(topBackView)
        contentView.addSubview(bottomBackView)

        topBackView.addSubview(rssiIcon)
        topBackView.addSubview(rssiLabel)
        topBackView.addSubview(macLabel)
        topBackView.addSubview(connectButton)

        bottomBackView.addSubview(batteryIcon)
        bottomBackView.addSubview(batteryLabel)
        bottomBackView.addSubview(timeLabel)

        layer.masksToBounds = true
        layer.cornerRadius = 4
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        topBackView.snp.remakeConstraints { make in
            make.left.right.top.equalToSuperview()
            make.height.equalTo(40)
        }
        rssiIcon.snp.remakeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(10)
            make.width.equalTo(rssiIconWidth)
            make.height.equalTo(rssiIconHeight)
        }
        rssiLabel.snp.remakeConstraints { make in
            make.centerX.equalTo(rssiIcon)
            make.width.equalTo(40)
            make.top.equalTo(rssiIcon.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
        macLabel.snp.remakeConstraints { make in
            make.left.equalTo(rssiIcon.snp.right).offset(20)
            make.centerY.equalTo(rssiIcon)
            make.right.equalTo(connectButton.snp.left).offset(-8)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        connectButton.snp.remakeConstraints { make in
            make.right.equalTo(-offsetX)
            make.width.equalTo(connectButtonWidth)
            make.centerY.equalTo(topBackView)
            make.height.equalTo(connectButtonHeight)
        }
        bottomBackView.snp.remakeConstraints { make in
            make.left.right.equalToSuperview()
            make.top.equalTo(topBackView.snp.bottom)
            make.bottom.equalToSuperview()
        }
        batteryIcon.snp.remakeConstraints { make in
            make.left.equalTo(offsetX)
            make.width.equalTo(batteryIconWidth)
            make.centerY.equalTo(bottomBackView)
            make.height.equalTo(batteryIconHeight)
        }
        batteryLabel.snp.remakeConstraints { make in
            make.left.equalTo(batteryIcon.snp.right).offset(5)
            make.width.equalTo(65)
            make.centerY.equalTo(bottomBackView)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }
        timeLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(70)
            make.centerY.equalTo(batteryIcon)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
    }

    @objc private func connectButtonPressed() {
        guard let peripheral = dataModel?.peripheral else { return }
        delegate?.mk_bxa_connectPeripheral(peripheral)
    }

    private func updateContent() {
        guard let model = dataModel else { return }
        connectButton.isHidden = !model.connectEnable
        rssiLabel.text = "\(model.rssi)dBm"
        batteryLabel.text = model.battery
        macLabel.text = model.macAddress
        timeLabel.text = model.displayTime
        setNeedsLayout()
    }

    private func createLabel(font: UIFont) -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.rgb(184, 184, 184)
        label.textAlignment = .left
        label.font = font
        return label
    }
}
