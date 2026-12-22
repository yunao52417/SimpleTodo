//
//  ServiceAlert.swift
//  SimpleTodo
//
//  Created by yun on 2026/12/04.
//

import UIKit

class TodoServiceAlert {
    private let controller: UIViewController
    private let error: Error
    private let positive: () -> Void

    init(_ controller: UIViewController, positive: @escaping () -> Void = {}, error: Error) {
        self.controller = controller
        self.error = error
        self.positive = positive
    }

    func show() {
        var title: String?
        var message: String?

        if let error = error as? TodoError {
            switch error {
                // T01
            case .getTodos(let series, let code) where code == 100:
                message = "error1"
                // T01
            case .getTodos(let series, let code):
                message = "Todo取得に失敗しました。[\(series.code())-\(code)]"
                // T02
            case .postTodo(let series, let code):
                message = "Todo追加に失敗しました。[\(series.code())-\(code)]"
                // T03
            case .updateTodo(let series, let code):
                message = "Todo更新に失敗しました。[\(series.code())-\(code)]"
                // T04
            case .deleteTodo(let series, let code):
                message = "Todo削除に失敗しました。[\(series.code())-\(code)]"
            }
        }

        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)

        // 一般的に下記のような形で使うため、weak selfをするとshow()が終わった後にすぐメモリーから解除されpositive()が呼ばれなくなる。
        // TodoServiceAlert(self, error: error).show()

        let ok = UIAlertAction(title: "OK", style: .default) { _ in
            self.positive()
        }

        alertController.addAction(ok)

        controller.present(alertController, animated: true)
    }
}
