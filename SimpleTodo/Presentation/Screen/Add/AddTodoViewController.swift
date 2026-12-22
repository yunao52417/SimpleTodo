//
//  AddTodoViewController.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/21.
//

import UIKit

/// 新しいやることの入力画面（写真は任意）。AddTodo.storyboard からシートで表示する
final class AddTodoViewController: UIViewController {
    /// 追加ボタンで呼ばれる（タイトル, 選んだ写真）
    var onAdd: ((String, UIImage?) -> Void)?

    @IBOutlet private weak var addItem: UIBarButtonItem!
    @IBOutlet private weak var photoButton: UIButton!
    @IBOutlet private weak var photoView: UIImageView!
    @IBOutlet private weak var placeholderStack: UIStackView!
    @IBOutlet private weak var photoIcon: UIImageView!
    @IBOutlet private weak var photoLabel: UILabel!
    @IBOutlet private weak var textField: UITextField!

    private var selectedImage: UIImage?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        updateAddEnabled()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        textField.becomeFirstResponder()
    }

    /// 見た目はストーリーボードで設定済み。ここでは多言語の文言と、
    /// ストーリーボードでできない入力欄の左余白だけ設定する
    private func setupUI() {
        title = L10n.Main.addTitle
        addItem.title = L10n.Main.addAction
        photoButton.accessibilityLabel = L10n.Main.choosePhoto
        photoLabel.text = L10n.Main.choosePhoto
        photoIcon.image = UIImage(systemName: "photo.badge.plus",
                                  withConfiguration: UIImage.SymbolConfiguration(pointSize: 32))

        textField.placeholder = L10n.Main.inputPlaceholder
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
        textField.leftViewMode = .always
    }

    private func updateAddEnabled() {
        let text = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        addItem.isEnabled = !text.isEmpty
    }

    private func submit() {
        let text = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !text.isEmpty else { return }
        onAdd?(text, selectedImage)
        dismiss(animated: true)
    }

    // MARK: - Actions

    @IBAction private func cancelTapped(_ sender: UIBarButtonItem) {
        dismiss(animated: true)
    }

    @IBAction private func addTapped(_ sender: UIBarButtonItem) {
        submit()
    }

    @IBAction private func textChanged(_ sender: UITextField) {
        updateAddEnabled()
    }

    @IBAction private func photoTapped(_ sender: UIButton) {
        PhotoPicker.present(from: self) { [weak self] image in
            self?.selectedImage = image
            self?.photoView.image = image
            self?.placeholderStack.isHidden = true
        }
    }
}

extension AddTodoViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        submit()
        return true
    }
}
