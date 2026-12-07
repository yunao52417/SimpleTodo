//
//  TodoRepository.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/04.
//

import Foundation
import Combine

final class RemoteTodoRepository: TodoRepositoryProtocol {
    private let client: APIClientProtocol

    init(client: APIClientProtocol) {
        self.client = client
    }

    func fetchTodos() -> AnyPublisher<[Todo], TodoError> {
        return client.send(endpoint: .getTodos())
            .mapError { error in
                if let error = error as? APIError {
                    return TodoError.getTodos(series: .getTodoList, code: error.code())
                }

                // unknownを投げる
                return TodoError.getTodos(series: .getTodoList, code: APIError.unknown.code())
            }
            .eraseToAnyPublisher()
    }
}
