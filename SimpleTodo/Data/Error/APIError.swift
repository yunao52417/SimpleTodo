//
//  APIError.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/04.
//

import Foundation

/// API関連共通エラー
enum APIError: Error {
    case invalidURL
    case invalidResponse
    case httpStatus(Int)
    case decoding
    case encoding
    case transport
    case unknown

    func code() -> Int {
        switch self {
        case .invalidURL:
            return 1
        case .invalidResponse:
            return 2
        case .httpStatus(let code):
            return code
        case .decoding:
            return 3
        case .encoding:
            return 4
        case .transport:
            return 5
        case .unknown:
            return 6

        }
    }
}
