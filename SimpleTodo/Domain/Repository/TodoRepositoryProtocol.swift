//
//  TodoRepositoryProtocol.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/04.
//

import Foundation
import Combine

protocol TodoRepositoryProtocol {
    func fetchTodos() -> AnyPublisher<[Todo], TodoError>
    func postTodo(todo: Todo)
    func updateTodo(todo: Todo)
    func deleteTodo(todo: Todo)
}
