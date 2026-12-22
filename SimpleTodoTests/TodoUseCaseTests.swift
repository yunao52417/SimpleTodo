//
//  TodoUseCaseTests.swift
//  SimpleTodoTests
//
//  Created by yun on 2026/12/23.
//

import Foundation
import Combine
import Testing
@testable import SimpleTodo

/// UseCase + UserDefaultsTodoRepository の確認。「再起動」は UseCase を作り直して再現する
@MainActor
struct TodoUseCaseTests {
    private let defaults: UserDefaults
    private let directory = URL.temporaryDirectory.appending(path: UUID().uuidString)

    init() throws {
        defaults = try #require(UserDefaults(suiteName: "test-\(UUID().uuidString)"))
    }

    private func makeUseCase() -> TodoUseCase {
        TodoUseCase(repo: UserDefaultsTodoRepository(defaults: defaults, imageDirectory: directory))
    }

    /// UserDefaults の処理は同期なので、購読するとすぐ結果が返る
    private func run<T>(_ publisher: AnyPublisher<T, TodoError>) throws -> [T] {
        var values = [T]()
        var failure: TodoError?
        _ = publisher.sink { if case .failure(let error) = $0 { failure = error } }
            receiveValue: { values.append($0) }
        if let failure { throw failure }
        return values
    }

    private func todos() throws -> [Todo] {
        try #require(try run(makeUseCase().fetchTodos()).first)
    }

    private func imageFileCount() -> Int {
        (try? FileManager.default.contentsOfDirectory(atPath: directory.path()).count) ?? 0
    }

    @Test func restoresTodosAfterRelaunch() throws {
        let usecase = makeUseCase()
        _ = try run(usecase.addTodo(title: "A", imageData: nil))
        _ = try run(usecase.addTodo(title: "B", imageData: Data([1, 2])))
        _ = try run(usecase.toggleTodo(try todos()[1]))

        let restored = try todos()
        #expect(restored.map(\.title) == ["B", "A"])
        #expect(restored.map(\.id) == [2, 1])
        #expect(restored.map(\.completed) == [false, true])
        #expect(restored[0].imageData == Data([1, 2]))
    }

    @Test func deletesTodosAndImageFiles() throws {
        let usecase = makeUseCase()
        for title in ["A", "B", "C", "D"] { _ = try run(usecase.addTodo(title: title, imageData: Data([1]))) }
        _ = try run(usecase.deleteTodo(try todos()[0]))
        _ = try run(usecase.toggleTodo(try todos()[0]))
        _ = try run(usecase.toggleTodo(try todos()[1]))
        _ = try run(usecase.deleteCompletedTodos())

        #expect(try todos().map(\.title) == ["A"])
        #expect(imageFileCount() == 1)
    }

    @Test func setsAndRemovesImage() throws {
        let usecase = makeUseCase()
        _ = try run(usecase.addTodo(title: "A", imageData: nil))
        _ = try run(usecase.setImage(Data([9]), for: try todos()[0]))
        #expect(try todos()[0].imageData == Data([9]))

        _ = try run(usecase.setImage(nil, for: try todos()[0]))
        #expect(try todos()[0].imageData == nil)
        #expect(imageFileCount() == 0)
    }

    @Test func reportsErrorAndKeepsBrokenData() throws {
        let broken = Data("broken".utf8)
        defaults.set(broken, forKey: "todoList")
        #expect(throws: TodoError.self) { try todos() }
        #expect(throws: TodoError.self) { try run(makeUseCase().addTodo(title: "A", imageData: nil)) }
        #expect(defaults.data(forKey: "todoList") == broken)
    }
}
