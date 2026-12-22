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
    func addTodo(title: String, imageData: Data?) -> AnyPublisher<Void, TodoError>
    func toggleTodo(_ todo: Todo) -> AnyPublisher<Void, TodoError>
    func setImage(_ imageData: Data?, for todo: Todo) -> AnyPublisher<Void, TodoError>
    func deleteTodo(_ todo: Todo) -> AnyPublisher<Void, TodoError>
    func deleteCompletedTodos() -> AnyPublisher<Void, TodoError>
}

final class TodoUseCase: TodoUsecaseProtocol {
    private let repo: TodoRepositoryProtocol

    init(repo: any TodoRepositoryProtocol) {
        self.repo = repo
    }

    func fetchTodos() -> AnyPublisher<[Todo], TodoError> {
        return repo.fetchTodos()
    }

    /// id は今ある最大の id + 1 にする
    func addTodo(title: String, imageData: Data?) -> AnyPublisher<Void, TodoError> {
        return repo.fetchTodos()
            .flatMap { [repo] todos in
                let id = (todos.map(\.id).max() ?? 0) + 1
                let todo = Todo(userId: 1, id: id, title: title, completed: false,
                                imageData: imageData, imageUpdatedAt: imageData == nil ? nil : .now)
                return repo.postTodo(todo: todo)
            }
            .eraseToAnyPublisher()
    }

    func toggleTodo(_ todo: Todo) -> AnyPublisher<Void, TodoError> {
        var todo = todo
        todo.completed.toggle()
        return repo.updateTodo(todo: todo)
    }

    /// `nil` で写真を削除する
    func setImage(_ imageData: Data?, for todo: Todo) -> AnyPublisher<Void, TodoError> {
        var todo = todo
        todo.imageData = imageData
        todo.imageUpdatedAt = imageData == nil ? nil : .now
        return repo.updateTodo(todo: todo)
    }

    func deleteTodo(_ todo: Todo) -> AnyPublisher<Void, TodoError> {
        return repo.deleteTodo(todo: todo)
    }

    /// 完了済みを 1 件ずつ順番に削除する
    func deleteCompletedTodos() -> AnyPublisher<Void, TodoError> {
        return repo.fetchTodos()
            .flatMap { [repo] todos in
                todos.filter(\.completed).publisher
                    .setFailureType(to: TodoError.self)
                    .flatMap(maxPublishers: .max(1)) { repo.deleteTodo(todo: $0) }
            }
            .eraseToAnyPublisher()
    }
}
