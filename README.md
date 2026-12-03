# Rails 学習リポジトリ（WSL環境）

Rails 学び直し用のリポジトリです。WSL 上の環境構築手順と、学習ダッシュボードで進めた内容のメモをここに残します。あとから見直して復習するための記録です。

- 学習の進め方：ダッシュボードのモジュール順に、1日1間ペースを目安
- 進捗サマリ：**1 / 14 モジュール完了**（フェーズ1 進行中）

---

## 学習メモ

モジュールごとに「やったこと」「Laravel との違い」「つまずいた点」を残します。新しいモジュールが終わるたびに、上に追記していきます。

### 1. 環境構築と全体像 — 2026-12-03 ✅ 完了

**やったこと**

- WSL2（Ubuntu）上で、導入済みの mise を使って Ruby をソースからビルドしてインストール
- gem を使って Rails をイストール
- `rails console` で User モデルを1件作成し、取得・削除まで行った（詳細は下の「手を動かす課題」）
- `rails server` で開発サーバーを起動し、ウェルカムページの表示を確認

**Laravel との違いメモ**

- バージョン管理まわりは、rbenv のような役割を mise が、Composer の役割を Bundler（`bundle`）が担う
- `rails` / `rake` コマンドが Laravel の `php artisan` に相当する
- `gem` が Laravel の Composer に相当する（ただし gem はシステム/ユーザー単位、Bundler はプロジェクト単位で依存管理）

**フレームワーク比較**

| 作業内容 | Ruby on Rails | Laravel | Next.js |
| --- | --- | --- | --- |
| プロジェクトの新規作成 | `rails new <app_name>` | `composer create-project laravel/laravel <app_name>` | `npx create-next-app@latest <app_name>` |
| コントローラーの生成 | `rails generate controller <Name>` | `php artisan make:controller <Name>` | なし（API Route は手書き） |
| ルトの定義 | `config/routes.rb` 記述 | `routes/web.php` などに記述 | ファイル配置で自動（`app/page.tsx` など） |
| コンポーネントの生成 | View/Partial（手書きが基本） | Blade コンポーネント（手書き） | なし（手書きまたは独自テンプレート） |
| モデルの生成 | `rails generate model <Name>` | `php artisan make:model <Name>` | なし（Prismaなど別途ORMを使う場合あり） |
| マイグレーションの生成 | `rails generate migration <Name>` | `php artisan make:migration <Name>` | なし（Prismaなど別途ORMを使う場合あり） |
| インタラクティブコンソール | `rails console` | `php artisan tinker` | なし（Node.js の `node` コマンドで代替） |
| 開発サーバー起動 | `rails server` | `php artisan serve` | `npm run dev` |
| 本番ビルド | なし（インタプリタ型） | なし（インタプリタ型） | `npm run build` |
| 本番サーバー起動 | `rails server`（productionモード） | `php artisan serve` | `npm start` |

**つまずいた点・注意点**

- `apt update` を忘れるとパッケージが 404 Not Found で取得できない
- Ruby のビルドに必要な依存ライブラリ（`libssl-dev`、`libyaml-dev` など）は事前に入れておく必要がある

**詳細**

- 具体的な手順は下の「セットアップ手順」に記録

#### 手を動かす課題：rails console で User モデルを1件作って取得する

**前提条件**

`rails new` 直後は User モデルが存在しないため、まず scaffold で作成する必要があります。

```bash
rails generate scaffold User name:string email:string
rails db:migrate
rails console
```

**1. rails console を起動**

```bash
rails console
```

**2. User を 1 件作成**

方法 A: `create` を使う

```ruby
user = User.create(
  name: 'Test User',
  email: 'test@example.com'
)
```

方法 B: Factory Bot を使う（設定済みの場合）

```ruby
user = FactoryBot.create(:user, email: 'test@example.com')
```

**3. 作成した User を取得・確認**

```ruby
# 最初の1件を取得して確認
User.first

# 全件取得
User.all

# 作成直後の変数を確認（同じセッション内のみ有効）
user
```

**4. User を削除**

方法 A: インスタンスから削除

```ruby
user = User.first
user.destroy
```

方法 B: 主キーを指定して削除

```ruby
User.destroy(1)
```

方法 C: 条件を指定して削除

```ruby
User.where(email: 'test@example.com').destroy_all
```

**5. 削除を確認**

```ruby
# レコードが空か確認（nil が返れば削除成功）
User.first

# 件数を確認（0 なら削除成功）
User.count
```

**6. rails console を終了**

```ruby
exit
```

**補足: ID を 1 から振り直したい場合**

Rails の `id` は通常、DB の auto-increment（自動採番）で管理されます。一度レコードを削除すると、次に作成したレコードの ID は連番で進み、`2` や `3` になることがあります。

ID を 1 からにしたい場合は、テーブルを作り直すのが最も簡単です。

```bash
rails db:migrate:reset
```

その後、再度 rails console で作成すると ID が 1 から始まります。

**トラブルシューティング**

`NameError: uninitialized constant User`

User モデルが存在しない、または読み込まれていない場合に発生します。

解決策：以下のコマンドを実行して User モデルと users テーブルを作成してください。

```bash
rails generate scaffold User name:string email:string
rails db:migrate
rails console
```

`NoMethodError` で `nil` に対してメソッドを呼び出しているようなエラー

削除後に `User.first` が `nil` を返すため、メソッドチェーンでエラーになることがあります。

```ruby
# 件数で確認する
User.count # 0 なら空
```

<!-- 次のモジュールからは、この形式で上に追記する：

### N. モジュール名 — YYYY-MM-DD ✅ 完了（または 🔄 学習中）

**やったこと**
-

**学んだこと・Laravel との違い**
-

**つまずいた点・注意点**
-

#### 手を動かす課題：課題名
-

-->

---

## セットアップ手順（モジュール1の詳細記録）

このドキュメントは、WSL（Ubuntu）上に `mise` を使って Ruby と Rails をインストールし、Rails プロジェクトを作成するまでの手順をまとめたものです。

### 1. 前提条件

- WSL2 がインストール済みであること
- Ubuntu（この手順では 22.04 Jammy を想定）がセットアップ済みであること

### 2. mise のインストール（すでにインストール済みのため参考）

```bash
sudo apt update && sudo apt install -y curl git
curl https://mise.run | sh
```

シェル設定ファイルに mise を読み込む設定を追加します。

```bash
echo 'eval "$(~/.local/bin/mise activate bash)"' >> ~/.bashrc
source ~/.bashrc
```

### 3. Ruby ビルドに必要な依存パッケージのインストール

mise で Ruby をソースからビルドするために必要なライブラリをインストールします。

```bash
sudo apt update
sudo apt install -y build-essential rustc libssl-dev libyaml-dev zlib1g-dev libgmp-dev
```

> **注意:** `apt update` を忘れると、パッケージが 404 Not Found で取得できないことがありま。

### 4. Ruby のインストール

```bash
mise use --global ruby@latest
```

バージョン確認:

```bash
ruby -v
```

### 5. Rails のインストール

```bash
gem install rails
```

バージョン確認:

```bash
rails -v
```

### 6. Rails プロジェクトの作成

```bash
rails new myapp
cd myapp
bundle install
rails db:create
```

### 7. 開発サーバーの起動

```bash
rails server
```

ブラウザ `http://localhost:3000` にアクセスすると、Rails のウェルカムページが表示されます。

### 8. プロジェクトの削除

必要に応じてプロジェクトディレクトリを丸ごと削除できます。

```bash
rm -rf myapp
```

### 9. トラブルシューティング

#### apt で 404 Not Found が出る

パッケージリストが古くなっている可能性があります。以下を実行してください。

```bash
sudo apt update
```

#### `gem install rails` で権限エラーが出る

mise 管理下の Ruby を使っている場合は通常発生しませんが、シスム Ruby を使っている場合は `--user-install` を付けるか、mise で Ruby を管理してください。

#### `rails new` 後に `sqlite3` 関連のエラーが出る

以下をインストールしてください。

```bash
sudo apt install libsqlite3-dev
```

### 10. 参考リンク

- [mise 公式ドキュメント](https://mise.jdx.dev/)
- [Ruby on Rails 公式ドキュメント](https://guides.rubyonrails.org/)
- [RubyGems 公式ドキュメント](https://guides.rubygems.org/)

---

## ライセンス

この README は自由にご利用ください。
