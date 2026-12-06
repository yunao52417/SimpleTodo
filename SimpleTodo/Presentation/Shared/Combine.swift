//
//  Combine.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/06.
//

import UIKit
import Combine

// MARK: - UIControl Event Publisher
extension UIControl {
    /// 指定した `UIControl.Event` が発生するたびに値を流す Publisher を返す。
    /// 購読がキャンセルされると、登録した UIAction も取り除かれる。
    func publisher(for event: UIControl.Event) -> AnyPublisher<Void, Never> {
        let subject = PassthroughSubject<Void, Never>()
        let action = UIAction { _ in subject.send() }
        addAction(action, for: event)

        return subject
            .handleEvents(receiveCancel: { [weak self] in
                self?.removeAction(action, for: event)
            })
            .eraseToAnyPublisher()
    }
}

extension UIButton {
    /// ボタンのタップ（`.touchUpInside`）を流す Publisher。
    func tapPublisher() -> AnyPublisher<Void, Never>{
        self.publisher(for: .touchUpInside)
    }
}


// MARK: - TableView DataSource
extension UITableView {
    /// 配列を流す Publisher をテーブルビューにバインドする（DiffableDataSource を使用）。
    ///
    /// - セルの再利用 ID は `Cell` のクラス名。
    /// - クラス名と同じ名前の xib があれば nib で登録し、なければクラスで登録する。
    /// - Publisher が値を流すたびにスナップショットを作り直してメインスレッドで反映する。
    /// - 戻り値の `AnyCancellable` を保持している間だけバインドが有効（dataSource もここで保持される）。
    /// - Parameters:
    ///   - publisher: 表示するアイテム配列を流す Publisher
    ///   - cellType: 使うセルの型
    ///   - configure: セルにアイテムを設定するクロージャ
    func bind<Item: Hashable, Cell: UITableViewCell>(
        _ publisher: AnyPublisher<[Item], Never>,
        cellType: Cell.Type,
        configure: @escaping (Cell, Item) -> Void
    ) -> AnyCancellable {
        let id = String(describing: Cell.self)
        let bundle = Bundle(for: Cell.self)
        if bundle.path(forResource: id, ofType: "nib") != nil {
            register(UINib(nibName: id, bundle: bundle), forCellReuseIdentifier: id)
        } else {
            register(Cell.self, forCellReuseIdentifier: id)
        }
        
        let dataSource = UITableViewDiffableDataSource<Int, Item>(tableView: self) { tv, indexPath, item in
            let cell = tv.dequeueReusableCell(withIdentifier: id, for: indexPath) as! Cell
            
            configure(cell, item)
            return cell
        }

        return publisher
            .receive(on: DispatchQueue.main)
            .sink { items in
                var snapshot = NSDiffableDataSourceSnapshot<Int, Item>()
                snapshot.appendSections([0])
                snapshot.appendItems(items)
                dataSource.apply(snapshot, animatingDifferences: true)
            }
    }
}
