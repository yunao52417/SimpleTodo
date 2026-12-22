//
//  TodoLocalDTO.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/23.
//

import Foundation

/// UserDefaults に JSON で保存する形。写真の本体は含めない（ファイルに保存する）
struct TodoLocalDTO: Codable {
    let userId: Int
    let id: Int
    let title: String
    let completed: Bool
    let createdAt: Date
    let imageUpdatedAt: Date?
}

extension TodoLocalDTO {
    init(_ todo: Todo) {
        self.init(userId: todo.userId, id: todo.id, title: todo.title, completed: todo.completed,
                  createdAt: todo.createdAt, imageUpdatedAt: todo.imageUpdatedAt)
    }

    func toEntity(imageData: Data?) -> Todo {
        return Todo(userId: userId, id: id, title: title, completed: completed,
                    createdAt: createdAt, imageData: imageData, imageUpdatedAt: imageUpdatedAt)
    }
}
