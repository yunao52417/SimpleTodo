//
//  MainViewController.swift
//  SimpleTodo
//
//  Created by yun on 2026/11/30.
//

import UIKit
import Combine

final class MainViewController: UIViewController {
    private let viewModel: MainViewModel
    private var cancellables = Set<AnyCancellable>()

    @IBOutlet private weak var filterControl: UISegmentedControl!
    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var addButton: UIButton!
    @IBOutlet private weak var countChip: UIButton!
    @IBOutlet private weak var moreItem: UIBarButtonItem!
    private var dataSource: UICollectionViewDiffableDataSource<Int, Todo>!

    // MARK: - Lifecycles
    
    init?(coder: NSCoder, viewModel: MainViewModel) {
        self.viewModel = viewModel
        super.init(coder: coder)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:viewModel:) を使ってください")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        self.setupUI()
        self.setupDataSource()
        self.bind()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        viewModel.onRefresh()
    }

    // MARK: - UI

    /// 見た目はストーリーボードで設定済み。ここでは
    /// ストーリーボードでできないこと（多言語の文言、メニュー、2 列レイアウト、余白）だけ行う
    private func setupUI() {
        self.title = L10n.Main.title
        navigationItem.rightBarButtonItem?.hidesSharedBackground = true

        // SF Symbols はコードで設定する（ストーリーボードの XML 指定では表示されなかったため）
        moreItem.image = UIImage(systemName: "ellipsis.circle")
        moreItem.accessibilityLabel = L10n.Main.more
        moreItem.menu = UIMenu(children: [UIDeferredMenuElement.uncached { [weak self] completion in
            completion(self?.makeMoreMenuItems() ?? [])
        }])

        for filter in MainViewModel.Filter.allCases {
            filterControl.setTitle(filter.title, forSegmentAt: filter.rawValue)
        }

        collectionView.collectionViewLayout = makeLayout()
        collectionView.contentInset.bottom = 96 // + ボタンの分

        addButton.configuration?.image = UIImage(
            systemName: "plus",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 22, weight: .bold)
        )
        addButton.accessibilityLabel = L10n.Main.addTitle
    }

    /// 2 列グリッド。高さは写真 + テキストで自動
    private func makeLayout() -> UICollectionViewLayout {
        let item = NSCollectionLayoutItem(layoutSize: .init(widthDimension: .fractionalWidth(0.5),
                                                            heightDimension: .estimated(190)))
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: .init(widthDimension: .fractionalWidth(1),
                                                                         heightDimension: .estimated(190)),
                                                       repeatingSubitem: item, count: 2)
        group.interItemSpacing = .fixed(12)
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 16
        section.contentInsets = NSDirectionalEdgeInsets(top: 4, leading: 20, bottom: 20, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    /// セルはストーリーボードのプロトタイプセル（Reuse ID: TodoCell）
    private func setupDataSource() {
        dataSource = UICollectionViewDiffableDataSource<Int, Todo>(collectionView: collectionView) { [weak self] cv, indexPath, item in
            let cell = cv.dequeueReusableCell(withReuseIdentifier: TodoCell.reuseIdentifier, for: indexPath) as! TodoCell
            cell.configure(item) {
                self?.viewModel.toggle(item)
            }
            return cell
        }
    }

    // MARK: - Bind

    private func bind() {
        viewModel.$todos
            .combineLatest(viewModel.$filter)
            .map { todos, filter in todos.filter(filter.matches) }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                guard let self else { return }
                var snapshot = NSDiffableDataSourceSnapshot<Int, Todo>()
                snapshot.appendSections([0])
                snapshot.appendItems(items)
                self.dataSource.apply(snapshot, animatingDifferences: true)
                self.updateEmptyState(items.isEmpty)
            }
            .store(in: &cancellables)

        viewModel.errorPublisher
            .sink { [weak self] error in
                guard let self = self else { return }
                TodoServiceAlert(self, error: error).show()
            }
            .store(in: &cancellables)

        viewModel.$todos
            .map { $0.filter { !$0.completed }.count }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] count in
                var config = self?.countChip.configuration
                config?.attributedTitle = AttributedString(
                    L10n.Main.remaining(count),
                    attributes: AttributeContainer([.font: UIFont.systemFont(ofSize: 13, weight: .bold)])
                )
                self?.countChip.configuration = config
                self?.countChip.sizeToFit()
            }
            .store(in: &cancellables)

        filterControl.publisher(for: .valueChanged)
            .compactMap { [weak self] in
                MainViewModel.Filter(rawValue: self?.filterControl.selectedSegmentIndex ?? 0)
            }
            .sink { [weak self] in self?.viewModel.filter = $0 }
            .store(in: &cancellables)

        addButton.tapPublisher()
            .sink { [weak self] in self?.presentAddScreen() }
            .store(in: &cancellables)
    }

    // MARK: - Delete completed

    private func makeMoreMenuItems() -> [UIMenuElement] {
        let count = viewModel.todos.filter(\.completed).count
        let action = UIAction(title: L10n.Main.deleteCompletedMenu(count),
                              image: UIImage(systemName: "trash"),
                              attributes: count == 0 ? [.destructive, .disabled] : .destructive) { [weak self] _ in
            self?.confirmDeleteCompleted(count)
        }
        return [action]
    }

    private func confirmDeleteCompleted(_ count: Int) {
        let alert = UIAlertController(title: L10n.Main.deleteCompletedTitle(count),
                                      message: L10n.Main.deleteCompletedMessage,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: L10n.Main.cancel, style: .cancel))
        alert.addAction(UIAlertAction(title: L10n.Main.deleteAction, style: .destructive) { [weak self] _ in
            self?.viewModel.deleteCompleted()
        })
        present(alert, animated: true)
    }

    // MARK: - Add

    private func presentAddScreen() {
        guard let nav = UIStoryboard(name: "AddTodo", bundle: nil).instantiateInitialViewController() as? UINavigationController,
              let addVC = nav.topViewController as? AddTodoViewController else { return }
        addVC.onAdd = { [weak self] title, image in
            self?.viewModel.add(title: title, imageData: image.flatMap { ImageLoader.jpegData(from: $0) })
        }
        if let sheet = nav.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.prefersGrabberVisible = true
        }
        present(nav, animated: true)
    }

    // MARK: - Empty state

    /// コレクションビューの backgroundView に表示する（フィルターや + ボタンを覆わない）
    private func updateEmptyState(_ isEmpty: Bool) {
        guard isEmpty else {
            collectionView.backgroundView = nil
            return
        }
        var config = UIContentUnavailableConfiguration.empty()
        config.image = UIImage(systemName: "photo.on.rectangle.angled")
        config.text = L10n.Main.emptyTitle
        config.secondaryText = L10n.Main.emptyMessage
        collectionView.backgroundView = UIContentUnavailableView(configuration: config)
    }
}

// MARK: - UICollectionViewDelegate

extension MainViewController: UICollectionViewDelegate {
    /// 長押しメニューから削除
    func collectionView(_ collectionView: UICollectionView,
                        contextMenuConfigurationForItemsAt indexPaths: [IndexPath],
                        point: CGPoint) -> UIContextMenuConfiguration? {
        guard let indexPath = indexPaths.first,
              let item = dataSource.itemIdentifier(for: indexPath) else { return nil }
        return UIContextMenuConfiguration(actionProvider: { [weak self] _ in
            let changePhoto = UIAction(title: L10n.Main.changePhoto,
                                       image: UIImage(systemName: "photo.badge.plus")) { _ in
                guard let self else { return }
                PhotoPicker.present(from: self) { [weak self] image in
                    guard let data = ImageLoader.jpegData(from: image) else { return }
                    self?.viewModel.setImage(data, for: item)
                }
            }
            let removePhoto = UIAction(title: L10n.Main.removePhoto,
                                       image: UIImage(systemName: "photo.badge.minus")) { _ in
                self?.viewModel.setImage(nil, for: item)
            }
            let delete = UIAction(title: L10n.Main.deleteAction,
                                  image: UIImage(systemName: "trash"),
                                  attributes: .destructive) { _ in
                self?.viewModel.delete(item)
            }
            let photoActions = item.imageData == nil ? [changePhoto] : [changePhoto, removePhoto]
            return UIMenu(children: [UIMenu(options: .displayInline, children: photoActions), delete])
        })
    }
}
