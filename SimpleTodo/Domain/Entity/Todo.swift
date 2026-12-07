//
//  Todo.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/04.
//

import Foundation

struct Todo: Hashable {
    let userId: Int
    let id: Int
    let title: String
    let completed: Bool
}
