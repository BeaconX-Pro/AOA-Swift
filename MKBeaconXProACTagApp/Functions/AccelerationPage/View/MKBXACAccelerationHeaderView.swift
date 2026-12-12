import UIKit
import SnapKit
import MKBaseSwiftModule
import MKSwiftCustomUI

public protocol MKBXACAccelerationHeaderViewDelegate: AnyObject {
    func bxa_updateThreeAxisNotifyStatus(_ notify: Bool)
}

public final class MKBXACAccelerationHeaderView: UIView {
    public weak var delegate: MKBXACAccelerationHeaderViewDelegate?

    private lazy var backView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.masksToBounds = true
        view.layer.cornerRadius = 8
        return view
    }()

    private lazy var syncButton: UIButton = {
        let button = UIButton(type: .custom)
        button.addTarget(self, action: #selector(syncButtonPressed), for: .touchUpInside)
        return button
    }()

    private lazy var synIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.image = bxaImage("bxa_threeAxisAcceLoadingIcon.png")
        return imageView
    }()

    private lazy var syncLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .center
        label.font = MKFont.font(10)
        label.text = "Sync"
        return label
    }()

    private lazy var dataLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(12)
        label.text = "X-axis:N/A;Y-axis:N/A;Z-axis:N/A"
        return label
    }()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(red: 242 / 255.0, green: 242 / 255.0, blue: 242 / 255.0, alpha: 1)
        addSubview(backView)
        backView.addSubview(syncButton)
        syncButton.addSubview(synIcon)
        backView.addSubview(syncLabel)
        backView.addSubview(dataLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        backView.snp.remakeConstraints { make in
            make.left.equalTo(5)
            make.right.equalTo(-5)
            make.top.equalTo(15)
            make.height.equalTo(60)
        }
        syncButton.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(30)
            make.top.equalTo(5)
            make.height.equalTo(30)
        }
        synIcon.snp.remakeConstraints { make in
            make.centerX.equalTo(syncButton)
            make.centerY.equalTo(syncButton)
            make.width.height.equalTo(25)
        }
        syncLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(25)
            make.top.equalTo(syncButton.snp.bottom).offset(2)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
        dataLabel.snp.remakeConstraints { make in
            make.left.equalTo(syncButton.snp.right).offset(5)
            make.right.equalTo(-15)
            make.centerY.equalTo(syncButton).offset(2)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
    }

    @objc private func syncButtonPressed() {
        syncButton.isSelected.toggle()
        synIcon.layer.removeAnimation(forKey: "bxa_synIconAnimationKey")
        delegate?.bxa_updateThreeAxisNotifyStatus(syncButton.isSelected)
        if syncButton.isSelected {
            //开始旋转
            let animation = CABasicAnimation(keyPath: "transform.rotation.z")
            animation.duration = 2
            animation.fromValue = 0
            animation.toValue = 2 * Double.pi
            animation.autoreverses = false
            animation.repeatCount = .greatestFiniteMagnitude
            animation.isRemovedOnCompletion = false
            synIcon.layer.add(animation, forKey: "bxa_synIconAnimationKey")
            syncLabel.text = "Stop"
            return
        }
        syncLabel.text = "Sync"
    }

    public func updateDataWithXData(_ xData: String, yData: String, zData: String) {
        let xDataString = "X-axis:\(xData)mg"
        let yDataString = "Y-axis:\(yData)mg"
        let zDataString = "Z-axis:\(zData)mg"
        dataLabel.text = "\(xDataString);\(yDataString);\(zDataString)"
    }
}
