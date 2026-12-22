//
//  LocalError.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/23.
//

import Foundation

/// 端末内保存の共通エラー
enum LocalError: Error {
    case decoding
    case encoding
    case notFound
    case imageFile
    case unknown

    func code() -> Int {
        switch self {
        case .decoding:
            return 1
        case .encoding:
            return 2
        case .notFound:
            return 3
        case .imageFile:
            return 4
        case .unknown:
            return 5
        }
    }
}
