//
//  SQLiteTodoRepository.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/08.
//

import Foundation
import Combine

final class SQLiteTodoRepository: TodoRepositoryProtocol {
    func fetchTodos() -> AnyPublisher<[Todo], TodoError> {

    }

    func postTodo(todo: Todo) {
        <#code#>
    }
    
    func updateTodo(todo: Todo) {
        <#code#>
    }
    
    func deleteTodo(todo: Todo) {
        <#code#>
    }
}
