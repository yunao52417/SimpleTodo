//
//  UserDefaultsTodoRepository.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/23.
//

import Foundation
import Combine

/// - 一覧: JSON にして UserDefaults に保存する
/// - 写真: UserDefaults には大きすぎるので「id.jpg」としてファイルに保存する
final class UserDefaultsTodoRepository: TodoRepositoryProtocol {
    private let key = "todoList"
    private let defaults: UserDefaults
    private let imageDirectory: URL

    init(defaults: UserDefaults = .standard,
         imageDirectory: URL = .applicationSupportDirectory.appending(path: "TodoImages")) {
        self.defaults = defaults
        self.imageDirectory = imageDirectory
    }

    // MARK: - TodoRepositoryProtocol

    func fetchTodos() -> AnyPublisher<[Todo], TodoError> {
        return publisher {
            try self.load().map { dto in
                let hasImage = dto.imageUpdatedAt != nil
                return dto.toEntity(imageData: hasImage ? try? Data(contentsOf: self.imageURL(dto.id)) : nil)
            }
        } mapError: { .getTodos(series: .getTodoList, code: $0) }
    }

    /// 新しいものを先頭に入れる
    func postTodo(todo: Todo) -> AnyPublisher<Void, TodoError> {
        return publisher {
            let dtos = try self.load()
            try self.saveImage(of: todo)
            try self.save([TodoLocalDTO(todo)] + dtos)
        } mapError: { .postTodo(series: .postTodo, code: $0) }
    }

    func updateTodo(todo: Todo) -> AnyPublisher<Void, TodoError> {
        return publisher {
            var dtos = try self.load()
            guard let index = dtos.firstIndex(where: { $0.id == todo.id }) else { throw LocalError.notFound }
            // 写真が変わったときだけファイルを書き直す
            if dtos[index].imageUpdatedAt != todo.imageUpdatedAt {
                try self.saveImage(of: todo)
            }
            dtos[index] = TodoLocalDTO(todo)
            try self.save(dtos)
        } mapError: { .updateTodo(series: .updateTodo, code: $0) }
    }

    func deleteTodo(todo: Todo) -> AnyPublisher<Void, TodoError> {
        return publisher {
            try self.save(self.load().filter { $0.id != todo.id })
            try? FileManager.default.removeItem(at: self.imageURL(todo.id))
        } mapError: { .deleteTodo(series: .deleteTodo, code: $0) }
    }

    // MARK: - Private

    /// 処理の結果を Publisher にする。購読されたときに実行し、失敗は TodoError に変換する
    private func publisher<T>(_ work: @escaping () throws -> T,
                              mapError: @escaping (Int) -> TodoError) -> AnyPublisher<T, TodoError> {
        return Deferred {
            Future { promise in
                do {
                    promise(.success(try work()))
                } catch {
                    let error = error as? LocalError ?? .unknown
                    promise(.failure(mapError(error.code())))
                }
            }
        }
        .eraseToAnyPublisher()
    }

    private func load() throws -> [TodoLocalDTO] {
        guard let data = defaults.data(forKey: key) else { return [] }
        do {
            return try JSONDecoder().decode([TodoLocalDTO].self, from: data)
        } catch {
            throw LocalError.decoding
        }
    }

    private func save(_ dtos: [TodoLocalDTO]) throws {
        do {
            defaults.set(try JSONEncoder().encode(dtos), forKey: key)
        } catch {
            throw LocalError.encoding
        }
    }

    private func imageURL(_ id: Int) -> URL {
        return imageDirectory.appending(path: "\(id).jpg")
    }

    /// 写真があれば書き込み、なければファイルを消す
    private func saveImage(of todo: Todo) throws {
        guard let data = todo.imageData else {
            try? FileManager.default.removeItem(at: imageURL(todo.id))
            return
        }
        do {
            try FileManager.default.createDirectory(at: imageDirectory, withIntermediateDirectories: true)
            try data.write(to: imageURL(todo.id), options: .atomic)
        } catch {
            throw LocalError.imageFile
        }
    }
}
