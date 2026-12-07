//
//  Error.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/04.
//

import Foundation

enum Series {
    case getTodoList

    func code() -> String {
        switch self {
        case .getTodoList:
            return "T01"
        }
    }
}

enum TodoError: Error {
    case getTodos(series: Series, code: Int)
}
