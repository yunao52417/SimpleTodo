//
//  TodoUsecase.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/04.
//

import Foundation
import Combine

protocol TodoUsecaseProtocol {
    init(repo: any TodoRepositoryProtocol)

    func fetchTodos() -> AnyPublisher<[Todo], TodoError>
}

final class TodoUseCase: TodoUsecaseProtocol {
    private let repo: TodoRepositoryProtocol

    init(repo: any TodoRepositoryProtocol) {
        self.repo = repo
    }

    func fetchTodos() -> AnyPublisher<[Todo], TodoError> {
        return repo.fetchTodos()
            .map { todos in
                let todos = todos.filter { todo in
                    return !todo.completed
                }

                return todos
            }
            .eraseToAnyPublisher()
    }
}
