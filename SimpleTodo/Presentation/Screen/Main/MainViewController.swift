//
//  MainViewController.swift
//  SimpleTodo
//
//  Created by yun on 2026/11/30.
//

import UIKit
import Combine

final class MainViewController: UIViewController {
    @IBOutlet weak var tableView: UITableView!
    private var cancellables = Set<AnyCancellable>()
    private let viewModel: MainViewModel

    init?(coder: NSCoder, viewModel: MainViewModel) {
        self.viewModel = viewModel
        super.init(coder: coder)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.bind()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    
        viewModel.onRefresh()
    }
    
    private func bind() {
        tableView.bind(viewModel.$todos.eraseToAnyPublisher(), cellType: TodoCell.self) { cell, item in
            cell.configure(item)
        }
        .store(in: &cancellables)

        viewModel.errorPublisher
            .sink { [weak self] error in
                guard let self = self else { return }
                TodoServiceAlert(self, error: error).show()
            }
            .store(in: &cancellables)
    }
}

