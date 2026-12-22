//
//  APIClient.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/04.
//

import Foundation
import Combine

enum HttpMethod: String {
    case get = "GET"
    case post = "POST"
}

struct Endpoint {
    let method: HttpMethod
    let path: String
    let args: [String: Any]?
    let parameters: (any Encodable)?
}

// TODO
extension Endpoint {
    static func getTodos() -> Endpoint {
        return Endpoint(method: .get, path: "/todos", args: nil, parameters: nil)
    }

    static func postTodo(todo: Todo) -> Endpoint {
        return Endpoint(method: .post, path: "/todo", args: nil, parameters: TodoDTO(todo))
    }
}

protocol APIClientProtocol {
    func makeRequest(endpoint: Endpoint) throws -> URLRequest
    func send<T: Decodable>(endpoint: Endpoint) -> AnyPublisher<T, Error>
}

final class APIClient: APIClientProtocol {
    private let session: URLSession
    private let host: String
    private let scheme: String
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(session: URLSession = .shared, host: String, scheme: String) {
        self.session = session
        self.host = host
        self.scheme = scheme
    }

    func makeRequest(endpoint: Endpoint) throws -> URLRequest {
        var components = URLComponents()
        components.host = host
        components.scheme = scheme
        components.path = endpoint.path


        if let args = endpoint.args, !args.isEmpty {
            args.forEach { arg in
                let item = URLQueryItem(name: arg.key, value: arg.value as? String)
                components.queryItems?.append(item)
            }
        }

        guard let url = components.url else {
            throw APIError.invalidURL
        }

        return URLRequest(url: url)
    }

    func send<T: Decodable>(endpoint: Endpoint) -> AnyPublisher<T, Error> {
        do {
            var request = try makeRequest(endpoint: endpoint)
            request.httpMethod = endpoint.method.rawValue
            if let encodable = endpoint.parameters {
                request.httpBody = try JSONEncoder().encode(encodable)
            }
            return session.dataTaskPublisher(for: request)
                .mapError { _ in APIError.transport }
                .tryMap { data , response in
                    guard let response = response as? HTTPURLResponse else {
                        throw APIError.invalidResponse
                    }

                    guard (200..<300).contains(response.statusCode) else {
                        throw APIError.httpStatus(response.statusCode)
                    }

                    return data
                }
                .decode(type: T.self, decoder: decoder)
                .mapError { error in
                    if let apiError = error as? APIError { return apiError }

                    return APIError.decoding
                }
                .eraseToAnyPublisher()
        } catch let error as APIError {
            return Fail(error: error).eraseToAnyPublisher()
        } catch let error as EncodingError {
            let error = APIError.encoding
            return Fail(error: error).eraseToAnyPublisher()
        } catch {
            let error = APIError.unknown
            return Fail(error: error).eraseToAnyPublisher()
        }
    }
}
