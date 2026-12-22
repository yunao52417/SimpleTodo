//
//  MainViewModel.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/07.
//

import Foundation
import Combine

final class MainViewModel {
    @Published private(set) var todos = [Todo]()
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

    func onRefresh() {
        fetchTodos()
    }
}
