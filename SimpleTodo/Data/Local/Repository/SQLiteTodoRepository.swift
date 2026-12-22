//
//  SQLiteTodoRepository.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/08.
//

import Foundation
import Combine

final class SQLiteTodoRepository: TodoRepositoryProtocol {
    // TODO: 未実装
    func fetchTodos() -> AnyPublisher<[Todo], TodoError> {
        return Fail(error: .getTodos(series: .getTodoList, code: LocalError.unknown.code())).eraseToAnyPublisher()
    }

    // TODO: 未実装
    func postTodo(todo: Todo) -> AnyPublisher<Void, TodoError> {
        return Fail(error: .postTodo(series: .postTodo, code: LocalError.unknown.code())).eraseToAnyPublisher()
    }

    // TODO: 未実装
    func updateTodo(todo: Todo) -> AnyPublisher<Void, TodoError> {
        return Fail(error: .updateTodo(series: .updateTodo, code: LocalError.unknown.code())).eraseToAnyPublisher()
    }

    // TODO: 未実装
    func deleteTodo(todo: Todo) -> AnyPublisher<Void, TodoError> {
        return Fail(error: .deleteTodo(series: .deleteTodo, code: LocalError.unknown.code())).eraseToAnyPublisher()
    }
}
