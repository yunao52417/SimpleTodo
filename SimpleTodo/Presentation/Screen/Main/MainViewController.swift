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
    private let viewModel = MainViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.bind()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    
        viewModel.onRefresh()
    }
    
    private func bind() {
//        tableView.bind(viewModel.$items.eraseToAnyPublisher(), cellType: TodoCell.self) { cell, item in
//            cell.configure(item)
//        }
//        .store(in: &cancellables)
    }


}

