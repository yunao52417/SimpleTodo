//
//  PhotoPicker.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/21.
//
//  PHPickerViewController をクロージャで使うための小さなラッパー。
//  PHPicker はライブラリへのアクセス許可が不要。
//

import UIKit
import PhotosUI

final class PhotoPicker: NSObject, PHPickerViewControllerDelegate {
    private var completion: ((UIImage) -> Void)?
    private var retainedSelf: PhotoPicker?

    static func present(from presenter: UIViewController, completion: @escaping (UIImage) -> Void) {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 1

        let picker = PHPickerViewController(configuration: config)
        let coordinator = PhotoPicker()
        coordinator.completion = completion
        coordinator.retainedSelf = coordinator // 選択が終わるまで自分を保持する
        picker.delegate = coordinator
        presenter.present(picker, animated: true)
    }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        let completion = self.completion
        retainedSelf = nil

        guard let provider = results.first?.itemProvider,
              provider.canLoadObject(ofClass: UIImage.self) else { return }
        provider.loadObject(ofClass: UIImage.self) { object, _ in
            guard let image = object as? UIImage else { return }
            DispatchQueue.main.async {
                completion?(image)
            }
        }
    }
}
