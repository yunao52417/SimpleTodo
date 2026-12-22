//
//  TodoCell.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/06.
//

import UIKit

/// 写真グリッドのセル: 写真（右上にチェック）/ タイトル / 追加日
final class TodoCell: UICollectionViewCell {
    static let reuseIdentifier = "TodoCell"

    @IBOutlet private weak var photoView: UIImageView!
    @IBOutlet private weak var checkButton: UIButton!
    @IBOutlet private weak var checkCircle: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var dateLabel: UILabel!

    private var onToggle: (() -> Void)?

    /// 角丸・影・色はストーリーボード（User Defined Runtime Attributes）で設定済み。
    /// borderColor は CGColor なのでストーリーボードで指定できず、ここで設定する
    override func awakeFromNib() {
        super.awakeFromNib()
        checkCircle.layer.borderColor = UIColor.white.cgColor
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onToggle = nil
        photoView.image = nil
    }

    @IBAction private func checkTapped(_ sender: UIButton) {
        onToggle?()
    }

    func configure(_ item: Todo, onToggle: @escaping () -> Void) {
        self.onToggle = onToggle

        if item.completed {
            titleLabel.attributedText = NSAttributedString(
                string: item.title,
                attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue,
                             .foregroundColor: UIColor.secondaryLabel]
            )
        } else {
            titleLabel.attributedText = NSAttributedString(
                string: item.title,
                attributes: [.foregroundColor: UIColor.label]
            )
        }
        dateLabel.text = item.createdAt.formatted(.dateTime.month().day())

        checkCircle.backgroundColor = item.completed ? AppColor.brand : UIColor.white.withAlphaComponent(0.55)
        checkCircle.image = item.completed
            ? UIImage(systemName: "checkmark", withConfiguration: UIImage.SymbolConfiguration(pointSize: 13, weight: .heavy))
            : nil
        photoView.alpha = item.completed ? 0.55 : 1

        checkButton.accessibilityLabel = item.title
        checkButton.accessibilityTraits = item.completed ? [.button, .selected] : .button

        // 登録写真があれば表示、なければ色タイル + アイコン
        photoView.backgroundColor = AppColor.tile(for: Int(item.createdAt.timeIntervalSince1970))
        if let data = item.imageData, let updatedAt = item.imageUpdatedAt,
           let image = ImageLoader.shared.image(from: data, key: "\(item.id)-\(updatedAt.timeIntervalSince1970)") {
            photoView.contentMode = .scaleAspectFill
            photoView.image = image
        } else {
            photoView.contentMode = .center
            photoView.tintColor = UIColor.black.withAlphaComponent(0.3)
            photoView.image = UIImage(systemName: "photo",
                                      withConfiguration: UIImage.SymbolConfiguration(pointSize: 30))
        }
    }
}
