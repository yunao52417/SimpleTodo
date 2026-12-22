//
//  L10n.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/21.
//
//  画面の文字列はすべてここから取得する。実際の文言は Localizable.xcstrings で管理（en / ja / ko）。
//

import Foundation

nonisolated enum L10n {
    enum Main {
        static var title: String { String(localized: "main.title") }
        static var inputPlaceholder: String { String(localized: "main.input.placeholder") }
        static var emptyTitle: String { String(localized: "main.empty.title") }
        static var emptyMessage: String { String(localized: "main.empty.message") }
        static var deleteAction: String { String(localized: "main.action.delete") }
        static var filterAll: String { String(localized: "main.filter.all") }
        static var filterOpen: String { String(localized: "main.filter.open") }
        static var filterDone: String { String(localized: "main.filter.done") }
        static var addTitle: String { String(localized: "main.add.title") }
        static var addAction: String { String(localized: "main.add.action") }
        static var cancel: String { String(localized: "main.cancel") }
        static var choosePhoto: String { String(localized: "main.photo.choose") }
        static var changePhoto: String { String(localized: "main.photo.change") }
        static var removePhoto: String { String(localized: "main.photo.remove") }
        static var more: String { String(localized: "main.more") }
        static var deleteCompletedMessage: String { String(localized: "main.deleteCompleted.message") }
        static func deleteCompletedMenu(_ count: Int) -> String { String(localized: "main.deleteCompleted.menu \(count)") }
        static func deleteCompletedTitle(_ count: Int) -> String { String(localized: "main.deleteCompleted.title \(count)") }
        static func remaining(_ count: Int) -> String { String(localized: "main.remaining \(count)") }
    }
}
