//
//  MainViewModel.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/07.
//

import Foundation
import Combine

final class MainViewModel {
    enum Filter: Int, CaseIterable {
        case all, open, done

        var title: String {
            switch self {
            case .all: L10n.Main.filterAll
            case .open: L10n.Main.filterOpen
            case .done: L10n.Main.filterDone
            }
        }

        func matches(_ todo: Todo) -> Bool {
            switch self {
            case .all: true
            case .open: !todo.completed
            case .done: todo.completed
            }
        }
    }

    @Published private(set) var todos = [Todo]()
    @Published var filter = Filter.all
    private var cancellables = Set<AnyCancellable>()
    private(set) var errorPublisher = PassthroughSubject<TodoError, Never>()
    private let usecase: TodoUsecaseProtocol


    init(usecase: TodoUsecaseProtocol) {
        self.usecase = usecase
    }

    private func fetchTodos() {
        self.usecase.fetchTodos()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.errorPublisher.send(error)
                }
            } receiveValue: { [weak self] todos in
                self?.todos = todos
            }
            .store(in: &cancellables)
    }

    /// 変更を実行し、終わったら一覧を読み直す
    private func execute(_ publisher: AnyPublisher<Void, TodoError>) {
        publisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.errorPublisher.send(error)
                }
                self?.fetchTodos()
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }

    func onRefresh() {
        fetchTodos()
    }

    func add(title: String, imageData: Data?) {
        execute(usecase.addTodo(title: title, imageData: imageData))
    }

    func toggle(_ todo: Todo) {
        execute(usecase.toggleTodo(todo))
    }

    /// `nil` で写真を削除する
    func setImage(_ imageData: Data?, for todo: Todo) {
        execute(usecase.setImage(imageData, for: todo))
    }

    func delete(_ todo: Todo) {
        execute(usecase.deleteTodo(todo))
    }

    func deleteCompleted() {
        execute(usecase.deleteCompletedTodos())
    }
}
