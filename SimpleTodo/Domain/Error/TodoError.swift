//
//  Error.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/04.
//

import Foundation

enum Series {
    case getTodoList
    case postTodo
    case updateTodo
    case deleteTodo

    func code() -> String {
        switch self {
        case .getTodoList:
            return "T01"
        case .postTodo:
            return "T02"
        case .updateTodo:
            return "T03"
        case .deleteTodo:
            return "T04"
        }
    }
}

enum TodoError: Error {
    case getTodos(series: Series, code: Int)
    case postTodo(series: Series, code: Int)
    case updateTodo(series: Series, code: Int)
    case deleteTodo(series: Series, code: Int)
}
