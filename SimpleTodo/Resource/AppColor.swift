//
//  AppColor.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/21.
//
//  アプリの色はすべてここから取得する。色の値は Assets.xcassets の Color Set で管理（ダークモード含む）。
//

import UIKit

enum AppColor {
    /// アクセント（チェック済みの丸など）
    static var brand: UIColor { UIColor(resource: .brand) }
    /// 残り件数チップの背景
    static var brandSoft: UIColor { UIColor(resource: .brandSoft) }
    /// 残り件数チップの文字
    static var brandStrong: UIColor { UIColor(resource: .brandStrong) }

    /// 画像読み込み前のタイル色（seed から決める）
    static func tile(for seed: Int?) -> UIColor {
        tiles[abs(seed ?? 0) % tiles.count]
    }

    private static let tiles: [UIColor] = [
        UIColor(red: 0.96, green: 0.84, blue: 0.78, alpha: 1),
        UIColor(red: 0.80, green: 0.89, blue: 0.84, alpha: 1),
        UIColor(red: 0.83, green: 0.86, blue: 0.95, alpha: 1),
        UIColor(red: 0.95, green: 0.89, blue: 0.72, alpha: 1),
        UIColor(red: 0.88, green: 0.83, blue: 0.93, alpha: 1),
        UIColor(red: 0.81, green: 0.90, blue: 0.92, alpha: 1),
    ]
}
