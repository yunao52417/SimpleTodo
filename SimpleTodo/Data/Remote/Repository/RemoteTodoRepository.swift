//
//  TodoRepository.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/04.
//

import Foundation
import Combine

final class RemoteTodoRepository: TodoRepositoryProtocol {
    private let client: any APIClientProtocol

    init(client: any APIClientProtocol) {
        self.client = client
    }

    func fetchTodos() -> AnyPublisher<[Todo], TodoError> {
        return client.send(endpoint: .getTodos())
            .map { (dtos: [TodoDTO]) in dtos.map { $0.toEntity() } }
            .mapError { error in
                if let error = error as? APIError {
                    return TodoError.getTodos(series: .getTodoList, code: error.code())
                }

                // unknownを投げる
                return TodoError.getTodos(series: .getTodoList, code: APIError.unknown.code())
            }
            .eraseToAnyPublisher()
    }

    // TODO: 未実装
    func postTodo(todo: Todo) -> AnyPublisher<Void, TodoError> {
        return Fail(error: .postTodo(series: .postTodo, code: APIError.unknown.code())).eraseToAnyPublisher()
    }

    // TODO: 未実装
    func updateTodo(todo: Todo) -> AnyPublisher<Void, TodoError> {
        return Fail(error: .updateTodo(series: .updateTodo, code: APIError.unknown.code())).eraseToAnyPublisher()
    }

    // TODO: 未実装
    func deleteTodo(todo: Todo) -> AnyPublisher<Void, TodoError> {
        return Fail(error: .deleteTodo(series: .deleteTodo, code: APIError.unknown.code())).eraseToAnyPublisher()
    }
}
