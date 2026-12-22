//
//  Todo.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/04.
//

import Foundation

/// Diffable DataSource で使うため nonisolated + Sendable にする
nonisolated struct Todo: Hashable, Sendable {
    let userId: Int
    let id: Int
    var title: String
    var completed: Bool
    var createdAt: Date = .now
    /// 登録写真（JPEG）
    var imageData: Data?
    /// 写真を登録・変更した日時（キャッシュキーに使う）
    var imageUpdatedAt: Date?
}
