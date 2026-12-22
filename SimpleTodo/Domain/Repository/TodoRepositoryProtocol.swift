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
    func postTodo(todo: Todo) -> AnyPublisher<Void, TodoError>
    func updateTodo(todo: Todo) -> AnyPublisher<Void, TodoError>
    func deleteTodo(todo: Todo) -> AnyPublisher<Void, TodoError>
}
