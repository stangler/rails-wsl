# Rails 学習リポジトリ（WSL環境）

Rails 学び直し用のリポジトリです。WSL 上の環境構築手順と、学習ダッシュボードで進めた内容のメモをここに残します。あとから見直して復習するための記録です。

- 学習の進め方：ダッシュボードのモジュール順に、1日1時間ペースを目安
- 進捗サマリ：**3 / 14 モジュール完了**（フェーズ1 進行中）

---

## 学習メモ

モジュールごとに「やったこと」「Laravel との違い」「つまずいた点」を残します。新しいモジュールが終わるたびに、下に追記していきます。

### 1. 環境構築と全体像 — 2026-12-03 ✅ 完了

**やったこと**

- WSL2（Ubuntu）上で、導入済みの mise を使って Ruby をソースからビルドしてインストール
- gem を使って Rails をインストール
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
| ルートの定義 | `config/routes.rb` に記述 | `routes/web.php` などに記述 | ファイル配置で自動（`app/page.tsx` など） |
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

`rails new` 直後は User モデルが存在しないため、まず scaffold で作成する必要がある。

```bash
rails generate scaffold User name:string email:string password:string
rails db:migrate
rails console
```

すでに `name` と `email` だけで作成済みの場合は、`rails generate migration AddPasswordToUsers password:string` と `rails db:migrate` で列を追加する。`password` は今回の使い捨て行用で、ハッシュ化せず平文のまま保存される。

**1. rails console を起動**

```bash
rails console
```

**2. User を 1 件作成**

方法 A: `create` を使う

```ruby
user = User.create(
  name: 'Test User',
  email: 'test@example.com',
  password: 'password'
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
rails generate scaffold User name:string email:string password:string
rails db:migrate
rails console
```

`NoMethodError` で `nil` に対してメソッドを呼び出しているようなエラー

削除後に `User.first` が `nil` を返すため、メソッドチェーンでエラーになることがあります。

```ruby
# 件数で確認する
User.count # 0 なら空
```


### 2. ルーティングとコントローラ — 2026-12-03 ✅ 完了

**やったこと**

- `config/routes.rb` に `resources :articles` を追加し、記事CRUDの7ルートを一括定義
- `rails generate controller Articles` でコントローラを生成
- `rails routes` で7つのルートが正しく定義されていることを確認
- ブラウザで `/articles`、`/articles/new`、`/articles/1`、`/articles/1/edit` にアクセスし、各アクションが呼ばれることを確認

**Laravel との違いメモ**

- Rails の `resources :articles` は Laravel の `Route::resource('articles', ...)` に相当する
- Rails のコントローラ名は複数形（`ArticlesController`）、Laravel は `ArticleController`
- Rails の `params[:id]` で URL パラメータを取得する、Laravel は引数で受け取る
- Rails のルートヘルパは `_path` / `_url` 形式（`articles_path`、`article_path(1)`）

#### 手を動かす課題：記事CRUDのルートを resources で定義し、rails routes で確認する

**1. config/routes.rb に resource ルートを追加**

```ruby
Rails.application.routes.draw do
  resources :articles
end
```

**2. コントローラを生成**

```bash
rails generate controller Articles
```

**3. ルート一覧を確認**

```bash
rails routes
```

以下の7ルートが表示されることを確認する。

| HTTPメソッド | URL | アクション | ルート名 |
|---|---|---|---|
| GET | `/articles` | `index` | `articles` |
| GET | `/articles/new` | `new` | `new_article` |
| POST | `/articles` | `create` | `articles` |
| GET | `/articles/:id` | `show` | `article` |
| GET | `/articles/:id/edit` | `edit` | `edit_article` |
| PATCH/PUT | `/articles/:id` | `update` | `article` |
| DELETE | `/articles/:id` | `destroy` | `article` |

**4. コントローラに7つのアクションを実装**

```ruby
class ArticlesController < ApplicationController
  def index
    render plain: '記事一覧ページ'
  end

  def new
    render plain: '記事作成フォーム'
  end

  def create
    render plain: '記事を保存しました'
  end

  def show
    render plain: "記事詳細: ID = #{params[:id]}"
  end

  def edit
    render plain: "記事編集フォーム: ID = #{params[:id]}"
  end

  def update
    render plain: "記事を更新しました: ID = #{params[:id]}"
  end

  def destroy
    render plain: "記事を削除しました: ID = #{params[:id]}"
  end
end
```

**5. ブラウザで動作確認**

```bash
rails server
```

- `http://localhost:3000/articles` → "記事一覧ページ"
- `http://localhost:3000/articles/new` → "記事作成フォーム"
- `http://localhost:3000/articles/1` → "記事詳細: ID = 1"
- `http://localhost:3000/articles/1/edit` → "記事編集フォーム: ID = 1"

#### Rails と Laravel の対応表

| 項目 | Rails | Laravel |
|---|---|---|
| resourceルート定義 | `resources :articles` | `Route::resource('articles', ...)` |
| コントローラ生成 | `rails generate controller` | `php artisan make:controller` |
| ルート確認 | `rails routes` | `php artisan route:list` |
| 開発サーバ起動 | `rails server` | `php artisan serve` |
| ルートヘルパ | `article_path(@article)` | `route('articles.show', $article)` |
| URLパラメータ取得 | `params[:id]` | `show(string $id)` 引数で受け取る |


### 3. ビュー・テンプレート（ERB） — 2026-12-04 ✅ 完了

**やったこと**

- `app/views/layouts/articles.html.erb` に共通レイアウトを作成（`yield` で差し込み位置を指定）
- `app/views/shared/_card.html.erb` にパーシャル（部品）を作成
- `app/views/articles/index.html.erb`（一覧）と `show.html.erb`（詳細）を作成
- `ArticlesController` の `index` / `show` を、インスタンス変数（`@articles` / `@article`）を設定してビューを描画する形に変更（記事データは配列で固定、存在しない ID は 404）
- `bin/rails runner` で一覧・詳細の HTML 出力をサーバーなしで確認
- ブラウザで `/articles`、`/articles/1`、`/articles/99`（404）を確認

**Laravel との違いメモ**

- Rails は `layouts/articles.html.erb` が `ArticlesController` と**名前が一致するので自動で適用**される。Laravel は子ビューで `@extends('layouts.app')` と明示する
- Rails の `yield` / `content_for` は、Laravel の `@yield` / `@section` に相当する
- Rails のパーシャル（`render layout:` でブロックを渡す形）は、Laravel の `<x-card>`（中身は `$slot`）に相当する
- 値の出力は `<%= %>` が自動エスケープ、`raw` がエスケープなし。Laravel では `{{ }}` が自動エスケープ、`{!! !!}` がエスケープなし
- Rails の `article_path(id)` は、Laravel の `route('articles.show', $id)` に相当する
- ビューへのデータ渡しは、Rails はインスタンス変数（`@articles`）、Laravel は `view('...', [...])` の第 2 引数

**つまずいた点・注意点**

- タイトルの差し替えは、ページ側で `content_for :title, "..."`、レイアウト側で `yield(:title)` を使う
- パーシャルにブロックを渡すには `render layout: "shared/card", locals: { title: ... } do ... end` と書き、パーシャル側で `yield` する
- `bin/rails runner "puts ArticlesController.render(:index, assigns: { ... })"` を使うと、サーバーを立てずに HTML を確認できる
- `raw` は信頼できる HTML にだけ使う。ユーザー入力を出すと XSS の原因になる
- 存在しない ID は `head :not_found` で 404 にする

#### 手を動かす課題：記事一覧・詳細画面を共通レイアウト付きで作る

**1. ディレクトリを作成**

```bash
mkdir -p app/views/layouts app/views/shared app/views/articles
```

**2. 共通レイアウト（`app/views/layouts/articles.html.erb`）**

```erb
<!DOCTYPE html>
<html lang="ja">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><%= yield(:title) %> | Articles</title>
  <%= csrf_meta_tags %>
  <style>
    body { font-family: sans-serif; margin: 0; color: #222; }
    header { background: #cc0000; padding: 12px 24px; }
    header a { color: #fff; font-weight: bold; text-decoration: none; }
    main { max-width: 720px; margin: 24px auto; padding: 0 16px; }
    footer { text-align: center; color: #888; padding: 24px; }
    .card { border: 1px solid #ddd; border-radius: 8px; padding: 16px; }
  </style>
</head>
<body>
  <header><%= link_to "Articles", articles_path %></header>
  <main>
    <%= yield %>
  </main>
  <footer>rails-wsl</footer>
</body>
</html>
```

**3. パーシャル（`app/views/shared/_card.html.erb`）**

```erb
<div class="card">
  <h2><%= title %></h2>
  <div><%= yield %></div>
</div>
```

**4. 一覧（`app/views/articles/index.html.erb`）**

```erb
<% content_for :title, "記事一覧" %>

<h1>記事一覧</h1>

<% if @articles.empty? %>
  <p>記事なし</p>
<% else %>
  <ul>
    <% @articles.each do |article| %>
      <li>
        <%= link_to article[:title], article_path(article[:id]) %>
      </li>
    <% end %>
  </ul>
<% end %>
```

**5. 詳細（`app/views/articles/show.html.erb`）**

```erb
<% content_for :title, @article[:title] %>

<%= render layout: "shared/card", locals: { title: @article[:title] } do %>
  <p><%= raw @article[:body] %></p>
  <p>エスケープ表示: <%= @article[:body] %></p>
<% end %>

<p><%= link_to "一覧へ戻る", articles_path %></p>
```

**6. コントローラ（`app/controllers/articles_controller.rb`）**

```ruby
class ArticlesController < ApplicationController
  def index
    @articles = articles
  end

  def new
    render plain: '記事作成フォーム'
  end

  def create
    render plain: '記事を保存しました'
  end

  def show
    @article = articles.find { |article| article[:id] == params[:id].to_i }

    head :not_found if @article.nil?
  end

  def edit
    render plain: "記事編集フォーム: ID = #{params[:id]}"
  end

  def update
    render plain: "記事を更新しました: ID = #{params[:id]}"
  end

  def destroy
    render plain: "記事を削除しました: ID = #{params[:id]}"
  end

  private

  def articles
    [
      { id: 1, title: 'ERBの基本', body: 'レイアウトは <strong>yield</strong> を使う' },
      { id: 2, title: 'パーシャル', body: '<em>render layout</em> とブロックで部品化' },
      { id: 3, title: '制御構文', body: 'each と if で繰り返しと分岐' }
    ]
  end
end
```

**7. サーバーなしで HTML 出力を確認**

```bash
bin/rails runner "puts ArticlesController.render(:index, assigns: { articles: [{ id: 1, title: 'T1', body: 'B' }] })"
```

**8. ブラウザで動作確認**

```bash
bin/rails server
```

- `http://localhost:3000/articles` → 一覧、リンク3件、共通ヘッダー・フッター
- `http://localhost:3000/articles/1` → 詳細、カード表示。`raw` は太字、通常出力はタグが文字のまま表示
- `http://localhost:3000/articles/99` → 404

#### Rails と Laravel の対応表（ビュー）

| 項目 | Rails（ERB） | Laravel（Blade） |
|---|---|---|
| レイアウトの適用 | コントローラ名と同名のレイアウトが自動適用 | 子ビューに `@extends('layouts.app')` |
| 差し込み位置 | `yield` | `@yield('content')` |
| タイトルの差し替え | `content_for :title` | `@section('title', ...)` |
| 値の出力（エスケープあり） | `<%= x %>` | `{{ $x }}` |
| 値の出力（エスケープなし） | `<%= raw x %>` | `{!! $x !!}` |
| 繰り返し | `each` | `@foreach` / `@forelse` |
| 条件分岐 | `if` | `@if` |
| 部品化 | パーシャル + `render layout:` | `<x-card>` + `$slot` |
| ルートヘルパ | `article_path(id)` | `route('articles.show', $id)` |

---

<!-- 次のモジュールからは、この形式で下に追記する：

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

> **注意:** `apt update` を忘れると、パッケージが 404 Not Found で取得できないことがあります。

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

ブラウザで `http://localhost:3000` にアクセスすると、Rails のウェルカムページが表示されます。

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

mise 管理下の Ruby を使っている場合は通常発生しませんが、システム Ruby を使っている場合は `--user-install` を付けるか、mise で Ruby を管理してください。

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
