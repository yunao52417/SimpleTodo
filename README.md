# SimpleTodo

https://github.com/user-attachments/assets/7a3c6730-3128-433a-93fe-c48d7ce218bb

**Clean Architecture + MVVM** で設計した、写真を付けられる iOS の ToDo アプリです。UIKit と Combine で作っています。

- **Clean Architecture**：Presentation / Domain / Data の 3 層に分け、依存の向きを Domain に集めています
- **MVVM**：Combine で View と ViewModel をバインドし、画面の表示と状態を分けています
- **依存性の注入**：保存先は 1 か所の変更で差し替えられ、テストでも別の保存先を使えます

## 機能

- やることの追加（写真は任意）
- 完了チェック、すべて / 未完了 / 完了の絞り込み
- 長押しで写真の変更・削除、やることの削除
- 完了済みの一括削除
- アプリを再起動してもデータを保持
- 日本語、韓国語、英語に対応

## 技術

| 項目 | 内容 |
|---|---|
| 設計 | Clean Architecture、MVVM、Repository パターン、依存性の注入 |
| 言語 / UI | Swift、UIKit、Storyboard |
| 非同期 / バインディング | Combine |
| 一覧 | `UICollectionView` + Diffable Data Source + Compositional Layout |
| 保存 | UserDefaults（一覧）、ファイル（写真） |
| テスト | Swift Testing |
| 対象 | iOS 26.0 以上、iPhone |

外部ライブラリは使っていません。

## 実行方法

`SimpleTodo.xcodeproj` を Xcode で開き、`SimpleTodo` スキームを実行します。テストは `⌘U` で実行します。

## アーキテクチャ：Clean Architecture + MVVM

2 つの設計を、役割を分けて組み合わせています。

| 設計 | 担当する範囲 | 解決すること |
|---|---|---|
| Clean Architecture | アプリ全体の層の分け方 | 保存方法や通信の変更が、ルールや画面に影響しない |
| MVVM | Presentation 層の中の分け方 | 画面の表示と状態の管理が混ざらない |

### Clean Architecture：依存の向き

```
Presentation  ──→  Domain  ←──  Data
```

矢印は「知っている相手」を表します。Presentation と Data は Domain を知っていますが、**Domain はどちらも知りません**。Domain が import しているのは Foundation と Combine だけで、UIKit や UserDefaults には依存しません。

### MVVM：画面の分け方

```
View  ──操作──→  ViewModel  ──依頼──→  Model (Domain)
View  ←──状態──  ViewModel  ←──結果──  Model (Domain)
```

- **View** は表示と操作の受け取りだけを行い、`$todos` と `$filter` を購読して画面を更新します
- **ViewModel** は画面の状態を持ちますが、View を参照せず、UIKit も import しません
- **Model** は Domain 層の `Todo` と `TodoUseCase` です

### 全体の流れ

画面での操作は、上から下へ順番に渡されます。

```
[Presentation]  MainViewController           画面を表示し、操作を受け取る
                      ↓
[Presentation]  MainViewModel                画面の状態を持つ
                      ↓
[Domain]        TodoUseCase                  アプリのルールを実行する
                      ↓
[Domain]        TodoRepositoryProtocol       保存先の約束事
                      ↓
[Data]          UserDefaultsTodoRepository   実際に保存する
```

| 層 | 含まれるもの | 一言でいうと |
|---|---|---|
| Presentation | `MainViewController`、`MainViewModel` | 見せる |
| Domain | `TodoUseCase`、`TodoRepositoryProtocol` | ルールを決める |
| Data | `UserDefaultsTodoRepository` | 保存する |

### なぜプロトコルを挟むのか（依存性の逆転）

`TodoUseCase` が知っているのは「取得・追加・更新・削除ができる」という約束（`TodoRepositoryProtocol`）だけで、どこに保存されるかは知りません。そのため、約束を守るクラスであれば保存先を入れ替えられます。

```
TodoRepositoryProtocol
├── UserDefaultsTodoRepository   使用中
├── RemoteTodoRepository         取得のみ
└── SQLiteTodoRepository         未実装
```

保存先を変えても、画面や `TodoUseCase` のコードは変更しません。

### 各層の役割

#### App：組み立て

`SceneDelegate` がオブジェクトを作り、つなぎます。具体的な保存先の名前が出てくるのはここだけです。

```swift
let repo = UserDefaultsTodoRepository()      // 1. 保存先を作る
let usecase = TodoUseCase(repo: repo)        // 2. 保存先を渡す
// 3. MainViewModel(usecase: usecase) を MainViewController に渡す
```

必要なものを自分で作らず `init` で受け取るため（依存性の注入）、テストでは別の保存先を渡せます。

#### Presentation：画面と画面の状態

| 型 | 役割 |
|---|---|
| `MainViewController` | 一覧を表示し、ユーザーの操作を ViewModel に伝える |
| `MainViewModel` | 画面の状態（`todos`、`filter`）とエラーを公開し、UseCase を呼ぶ |
| `TodoCell` | やること 1 件を表示する |
| `AddTodoViewController` | 新しいやることの入力。結果は `onAdd` クロージャで渡す |
| `TodoServiceAlert` | `TodoError` をアラートの文言にして表示する |
| `ImageLoader`、`PhotoPicker` | 写真の縮小とキャッシュ、写真の選択 |

ViewModel は UIKit を import しません。写真は ViewController で JPEG の `Data` に変換してから渡します。

#### Domain：アプリのルール

| 型 | 役割 |
|---|---|
| `Todo` | アプリ内で使うやることのモデル |
| `TodoUseCase` | 追加、完了の切り替え、写真の変更、削除、完了済みの一括削除 |
| `TodoRepositoryProtocol` | 保存先が守る約束（取得、追加、更新、削除） |
| `TodoError` | 画面まで伝えるエラー |

新しい id の決め方や「完了済みだけを選んで消す」といったルールは UseCase にあります。保存先は渡された値を読み書きするだけです。

#### Data：保存と通信

| 型 | 役割 | 状態 |
|---|---|---|
| `UserDefaultsTodoRepository` | 端末内に保存 | **使用中** |
| `RemoteTodoRepository` + `APIClient` | サーバーから取得 | 取得のみ実装 |
| `SQLiteTodoRepository` | SQLite に保存 | 未実装 |
| `TodoLocalDTO` / `TodoDTO` | 保存用 / サーバー用の形式 | |
| `LocalError` / `APIError` | 保存 / 通信のエラー | |

DTO を `Todo` と分けているのは、保存形式やサーバーの応答が変わっても、変換コード（`toEntity()` など）の修正だけで済むようにするためです。

### データの流れ

例：やることをチェックしたとき

1. `MainViewController` が `viewModel.toggle(todo)` を呼ぶ
2. `MainViewModel` が `usecase.toggleTodo(todo)` を呼ぶ
3. `TodoUseCase` が完了状態を反転し、保存先に更新を頼む
4. `UserDefaultsTodoRepository` が保存する
5. 保存が終わると、`MainViewModel` が一覧を読み直して `todos` を更新する
6. `$todos` を購読している `MainViewController` が画面を更新する

ViewController は一覧を直接書き換えません。変更のたびに保存先から読み直すので、画面と保存内容がずれません。

絞り込みは `$todos` と `$filter` を `combineLatest` で合わせて行います。保存データには影響しません。

### エラー処理

エラーは層を越えるときに、その層の型に変換されます。

```
LocalError / APIError  →  TodoError  →  TodoServiceAlert
       (Data)             (Domain)       (Presentation)
```

アラートには `[T02-4]` のようなコードが付きます。

- 前半は操作：T01 取得、T02 追加、T03 更新、T04 削除
- 後半は原因：使用中の保存先に応じて `LocalError` または `APIError` の `code()` を参照

### 保存方法

| データ | 場所 |
|---|---|
| タイトル、完了状態、日付など | UserDefaults の `todoList` キー（JSON） |
| 写真 | `Application Support/TodoImages/<id>.jpg` |

UserDefaults は大きいデータに向かないため、写真はファイルに分けています。写真は保存前に長辺を最大 1024px に縮小します。保存済みの JSON を読み込めない場合は、上書きせずにエラーを返します。

### 保存先の変更方法

1. `TodoRepositoryProtocol` に準拠したクラスを作る
2. `SceneDelegate` の `let repo = ...` を差し替える

## フォルダ構成

```
SimpleTodo
├── App                 アプリの起動、オブジェクトの組み立て
├── Presentation
│   ├── Alert           エラーのアラート
│   ├── Screen          画面（Launch、Main、Add）
│   └── Shared          Combine の拡張、写真関連の共通コード
├── Domain
│   ├── Entity          Todo
│   ├── Error           TodoError
│   └── Repository      Repository のプロトコル、UseCase
├── Data
│   ├── Error           LocalError、APIError
│   ├── Local           UserDefaults、SQLite
│   └── Remote          APIClient、サーバー用の Repository
└── Resource            色、文言、画像
```

## テスト

`TodoUseCaseTests` では、UseCase と `UserDefaultsTodoRepository` をつないで確認します。実際のアプリのデータと混ざらないよう、テストごとに別の保存先を使います。

- 再起動しても一覧、順番、完了状態、写真が残ること
- 削除すると写真ファイルも消えること
- 写真の登録と削除
- 壊れたデータを読んだとき、エラーを返して元のデータを残すこと

## 今後の作業

- `RemoteTodoRepository` の追加、更新、削除（現在はエラーを返す）
- `SQLiteTodoRepository` 全体（現在はエラーを返す）
- `APIClient` でクエリパラメータ（`args`）が URL に付かない問題の修正
- エラーアラートの多言語対応（現在は日本語のみ）
