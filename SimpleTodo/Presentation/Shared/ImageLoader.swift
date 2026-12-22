//
//  ImageLoader.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/21.
//

import UIKit

/// 登録写真のデコード（メモリキャッシュ付き）と保存用の縮小
final class ImageLoader {
    static let shared = ImageLoader()
    private let cache = NSCache<NSString, UIImage>()

    /// 登録写真（Data）をデコードしてキャッシュする
    func image(from data: Data, key: String) -> UIImage? {
        if let hit = cache.object(forKey: key as NSString) { return hit }
        guard let image = UIImage(data: data) else { return nil }
        cache.setObject(image, forKey: key as NSString)
        return image
    }

    /// 保存前に長辺 maxPixel まで縮小して JPEG にする
    static func jpegData(from image: UIImage, maxPixel: CGFloat = 1024) -> Data? {
        let longest = max(image.size.width, image.size.height)
        let scale = min(1, maxPixel / longest)
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let resized = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        return resized.jpegData(compressionQuality: 0.8)
    }
}
