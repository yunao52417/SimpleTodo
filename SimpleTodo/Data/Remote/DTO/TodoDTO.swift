//
//  TodoDTO.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/07.
//

import Foundation

struct TodoDTO: Codable {
    let userId: Int
    let id: Int
    let title: String
    let completed: Bool
}

extension TodoDTO {
    init(_ todo: Todo) {
        self.init(userId: todo.userId, id: todo.id, title: todo.title, completed: todo.completed)
    }

    func toEntity() -> Todo {
        return Todo(userId: userId, id: id, title: title, completed: completed)
    }
}
