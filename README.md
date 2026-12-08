# Rails 学習リポジトリ（WSL環境）

Rails 学び直し用のリポジトリです。WSL 上の環境構築手順と、学習ダッシュボードで進めた内容のメモをここに残します。あとから見直して復習するための記録です。

- 学習の進め方：ダッシュボードのモジュール順に、1日1時間ペースを目安
- 進捗サマリ：**5 / 14 モジュール完了**（フェーズ1 進行中）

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
| プロジェクトの新規作成 | `rails new <app_name>` | `composer create-project laravel/laravel <app_name>` | `pnpm dlx create-next-app@latest <app_name>` |
| コントローラーの生成 | `rails generate controller <Name>` | `php artisan make:controller <Name>` | なし（API Route は手書き） |
| ルートの定義 | `config/routes.rb` に記述 | `routes/web.php` などに記述 | ファイル配置で自動（`app/page.tsx` など） |
| コンポーネントの生成 | View/Partial（手書きが基本） | Blade コンポーネント（手書き） | なし（手書きまたは独自テンプレート） |
| モデルの生成 | `rails generate model <Name>` | `php artisan make:model <Name>` | なし（Prismaなど別途ORMを使う場合あり） |
| マイグレーションの生成 | `rails generate migration <Name>` | `php artisan make:migration <Name>` | なし（Prismaなど別途ORMを使う場合あり） |
| インタラクティブコンソール | `rails console` | `php artisan tinker` | なし（Node.js の `node` コマンドで代替） |
| 開発サーバー起動 | `rails server` | `php artisan serve` | `pnpm run dev` |
| 本番ビルド | なし（インタプリタ型） | なし（インタプリタ型） | `pnpm run build` |
| 本番サーバー起動 | `rails server`（productionモード） | `php artisan serve` | `pnpm start` |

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

### 4. バリデーションとフォーム — 2026-12-06 ✅ 完了

**やったこと**

- 記事データが配列固定だったので、`bin/rails generate model Article title:string body:string` で `Article` モデルとマイグレーションを作成。`title` は `limit: 100`、`body` は長さ制限が無いので `t.text` に書き換えた
- `app/models/article.rb` に `validates :title, presence: true, length: { maximum: 100 }` と `validates :body, presence: true` を追加
- `ArticlesController#create` で `params.require(:article).permit(:title, :body)`（Strong Parameters）を通した `Article.new` を作り、`save` に成功したら従来どおり「記事を保存しました」、失敗したら `render :new, status: :unprocessable_content` で再表示
- `new` アクションで `@article = Article.new` を用意し、`app/views/articles/new.html.erb` を `form_with(model: @article)` で作成
- `config/application.rb` に `config.i18n.default_locale = :ja` と `available_locales` を設定し、`config/locales/ja.yml` にモデル名・属性名・エラーメッセージを日本語で定義
- 空送信・title 101文字・title 100文字ちょうど・正常値の4パターンを curl で確認（結果は下の「手を動かす課題」の手順8）
- `bin/rails test` は 7 runs / 0 failures で通過

**Laravel との違いメモ**

- 一番大きい違いは**バリデーションの置き場所**。Rails はモデルに `validates` を書き、`Article.new` した時点で `valid?` / `errors` が使える。Laravel はモデルに検証機構がなく、FormRequest の `rules()` か `$request->validate()` に書く。Rails の「モデル自身が正しさを知っている」設計に対して、Laravel は「リクエストが検証を担当し、モデルは保存だけ」という切り分け
- **Strong Parameters は FormRequest の代わりではない**。`params.require(:article).permit(:title, :body)` は「一括代入してよい属性を絞る」仕組みで、バリデーションはしない。Laravel では同じ役割をモデル側の `$fillable` / `$guarded` が担う。つまり、Rails は「許可＝コントローラ / 検証＝モデル」、Laravel は「検証＝FormRequest / 許可＝モデル」と、担当が入れ替わる
- Laravel の FormRequest に近い Rails の仕組みは、実は `ActiveModel::Model` を含むフォームオブジェクト（`app/forms/` などに自作する）や、コントローラの `before_action` で検証する書き方。Rails 標準の `validates` をモデルに書くと、管理画面や CSV インポートなど「同じ属性でも別ルール」が欲しくなったときに詰まりやすい。その時点でフォームオブジェクトに切り出すのが Rails 側の定石
- `authorize` に相当する仕組みは Rails の標準にはない。Pundit / CanCanCan などのポリシー層を別途入れる。FormRequest の `authorize()` は「認可の入口」を1クラスにまとめる点で、ポリシー層に近い
- 検証失敗時の挙動は、Rails は `render :new, status: :unprocessable_content` で同じ画面を描き直す。`@article` が入力値と `errors` を抱えたままなので、フォームビルダー（`form.text_field :title`）が値を自動で復元する。Laravel は 302 リダイレクト＋セッションに旧入力を持たせ、Blade 側で `old()` を呼ばないと値が残らない
- エラーの持ち主は、Rails が `@article.errors`（モデルインスタンス）、Laravel が `$errors`（セッション経由の `ViewErrorBag`）。Rails はモデルとエラーが結びついているので、どのオブジェクトのエラーかを意識せずに済む
- 日本語化は、Rails が `config/locales/ja.yml` ＋ `config.i18n.default_locale = :ja`、Laravel が `lang/ja/validation.php` ＋ `APP_LOCALE=ja`。属性名の日本語化は、Rails が `activerecord.attributes.article.title`、Laravel が `validation.attributes.title`

**つまずいた点・注意点**

- Rack 3.2 では `:unprocessable_entity` は非推奨。`status: :unprocessable_entity` と書くと警告が出るので、現行名の **`:unprocessable_content`** を使う（422 であること自体は同じ）。Rails 8.1 の scaffold が生成するコードも `:unprocessable_content` になっている
- `form_with(model: @article)` は `@article` が未保存なら `POST /articles` を自動で選ぶ。`new` アクションで `@article = Article.new` を用意し忘れると、ビューで `nil` を触って落ちる
- Strong Parameters の `params.require(:article)` は、フォームの `name` が `article[title]` の形になっていることが前提。`form_with` の `model:` を渡していれば自動でこの形になる
- `ja.yml` は `errors.format: "%{attribute}%{message}"` を定義して日本語語順（「タイトルを入力してください」）にしている。`errors.messages.blank` は「を入力してください」のように助詞から始める。`full_messages` はこの `format` を通した文字列を返す
- `errors.full_messages` は全項目分をまとめて返す。項目ごとに出すなら `errors.full_messages_for(:title)` を使う（`errors[:title]` は翻訳前のメッセージ）
- 検証失敗時は 422 で `new` のビューがそのまま返る。curl で確認するときはリダイレクトではないので `-L` は不要
- `rails-i18n` gem は今回入れていない。今回必要なメッセージは数個なので ja.yml に直接書いた。日付・時刻・通貨など一式の日本語ロケールが欲しくなったら `gem "rails-i18n"` を追加すれば、`ja.yml` の `errors` / `date` / `time` を丸ごと補える
- `bin/rails db:migrate` を忘れると、`Article` モデルがあってもテーブルが無く `SQLite3::SQLException: no such table: articles` になる

#### 手を動かす課題：投稿フォームにバリデーションを入れ、エラー時に入力値とメッセージを表示する

**1. Article モデルとマイグレーションを生成**

```bash
bin/rails generate model Article title:string body:string
```

生成された `db/migrate/xxxx_create_articles.rb` の `title` に `limit: 100` を付ける（任意。DB 側でも長さを制限する）。

```ruby
class CreateArticles < ActiveRecord::Migration[8.1]
  def change
    create_table :articles do |t|
      t.string :title, limit: 100
      t.text :body

      t.timestamps
    end
  end
end
```

```bash
bin/rails db:migrate
```

**2. モデルにバリデーションを追加（`app/models/article.rb`）**

```ruby
class Article < ApplicationRecord
  validates :title, presence: true, length: { maximum: 100 }
  validates :body, presence: true
end
```

**3. ロケール設定（`config/application.rb`）**

```ruby
module RailsWsl
  class Application < Rails::Application
    config.load_defaults 8.1
    config.autoload_lib(ignore: %w[assets tasks])

    # アプリ全体の既定ロケールを日本語にする
    config.i18n.default_locale = :ja
    config.i18n.available_locales = [ :ja, :en ]
  end
end
```

**4. 日本語ロケール（`config/locales/ja.yml`）**

```yaml
ja:
  activerecord:
    models:
      article: 記事
    attributes:
      article:
        title: タイトル
        body: 本文
    errors:
      messages:
        record_invalid: "バリデーションに失敗しました: %{errors}"

  errors:
    format: "%{attribute}%{message}"
    messages:
      blank: を入力してください
      too_long: は%{count}文字以内で入力してください
      required: を入力してください

  activemodel:
    errors:
      messages:
        blank: を入力してください
        too_long: は%{count}文字以内で入力してください

  time:
    formats:
      default: "%Y/%m/%d %H:%M"

  date:
    formats:
      default: "%Y/%m/%d"
```

**5. コントローラ（`app/controllers/articles_controller.rb`）**

```ruby
class ArticlesController < ApplicationController
  def index
    @articles = articles
  end

  def new
    @article = Article.new
  end

  def create
    @article = Article.new(article_params)

    if @article.save
      render plain: "記事を保存しました"
    else
      render :new, status: :unprocessable_content
    end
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

  # Strong Parameters。記事フォームから受け取ってよい属性だけを許可する。
  def article_params
    params.require(:article).permit(:title, :body)
  end

  def articles
    [
      { id: 1, title: "ERBの基本", body: "レイアウトは <strong>yield</strong> を使う" },
      { id: 2, title: "パーシャル", body: "<em>render layout</em> とブロックで部品化" },
      { id: 3, title: "制御構文", body: "each と if で繰り返しと分岐" }
    ]
  end
end
```

**6. 投稿フォーム（`app/views/articles/new.html.erb`）**

```erb
<% content_for :title, "記事作成" %>

<h1>記事作成</h1>

<% if @article.errors.any? %>
  <div class="alert-error">
    <p>入力内容に <%= @article.errors.count %> 件のエラーがあります。</p>
    <ul>
      <% @article.errors.full_messages.each do |message| %>
        <li><%= message %></li>
      <% end %>
    </ul>
  </div>
<% end %>

<%= form_with(model: @article, url: articles_path) do |form| %>
  <div class="field">
    <%= form.label :title %>
    <%= form.text_field :title, class: @article.errors[:title].any? ? "is-invalid" : "" %>
    <% if @article.errors[:title].any? %>
      <p class="error-message"><%= @article.errors.full_messages_for(:title).first %></p>
    <% end %>
  </div>

  <div class="field">
    <%= form.label :body %>
    <%= form.text_area :body, rows: 6, class: @article.errors[:body].any? ? "is-invalid" : "" %>
    <% if @article.errors[:body].any? %>
      <p class="error-message"><%= @article.errors.full_messages_for(:body).first %></p>
    <% end %>
  </div>

  <%= form.submit "保存する" %>
<% end %>

<p><%= link_to "一覧へ戻る", articles_path %></p>
```

**7. レイアウトにエラー表示用のスタイルを追記（`app/views/layouts/articles.html.erb` の `<style>` 内）**

```css
.field { margin-bottom: 16px; }
.field label { display: block; font-weight: bold; margin-bottom: 4px; }
.field input[type="text"], .field textarea { width: 100%; box-sizing: border-box; padding: 8px; border: 1px solid #ccc; border-radius: 4px; font: inherit; }
.is-invalid { border-color: #d32f2f; }
.error-message { color: #d32f2f; font-size: 0.9rem; margin: 4px 0 0; }
.alert-error { border: 1px solid #d32f2f; background: #fdecea; color: #d32f2f; border-radius: 8px; padding: 12px 16px; margin-bottom: 16px; }
.alert-error ul { margin: 8px 0 0; padding-left: 20px; }
```

**8. ブラウザで動作確認**

```bash
bin/rails server
```

- `http://localhost:3000/articles/new` → フォームが表示される
- 空のまま送信 → 422 で「タイトルを入力してください」「本文を入力してください」
- タイトルに101文字入れて送信 → 「タイトルは100文字以内で入力してください」。入力した101文字と本文がフォームに残る
- タイトル100文字ちょうど → 「記事を保存しました」
- 正常な値 → 「記事を保存しました」

> 送信後に作ったレコードは `bin/rails runner "Article.delete_all"` で消しておくと、次回の確認がしやすい。

#### Rails と Laravel の対応表（バリデーション）

| 項目 | Rails | Laravel |
|---|---|---|
| 検証の記述場所 | モデルの `validates` | FormRequest の `rules()` / `$request->validate()` |
| 必須 | `presence: true` | `'required'` |
| 最大文字数 | `length: { maximum: 100 }` | `'max:100'` |
| 許可する属性の制限 | コントローラの Strong Parameters（`permit`） | モデルの `$fillable` / `$guarded` |
| 認可 | Pundit / CanCanCan などのポリシー層 | FormRequest の `authorize()` |
| 検証済みデータの取得 | `article_params`（Strong Parameters） | `$request->validated()` |
| 検証失敗時の応答 | `render :new, status: :unprocessable_content`（422） | 302 リダイレクト＋セッション |
| 入力値の復元 | `form_with` / `form.text_field` が自動で復元 | `old('title')` を明示 |
| エラーの参照 | `@article.errors.full_messages` | `$errors->all()` / `@error('title')` |
| 項目ごとのエラー | `@article.errors.full_messages_for(:title)` | `$errors->first('title')` |
| 属性名の日本語化 | `activerecord.attributes.article.title` | `validation.attributes.title` |
| ロケール設定 | `config.i18n.default_locale = :ja` | `APP_LOCALE=ja` |

---

### 5. ActiveRecord基礎 — 2026-12-06 ✅ 完了（Laravel版の「Eloquent基礎」に相当）

**やったこと**

- `articles` テーブルがモジュール4まで既に存在していた（`title:string`, `body:text`）ため、`published_at` 列だけを追加するマイグレーション `db/migrate/xxxx_add_published_at_to_articles.rb` を作成した。`published_at` は `datetime` で null 許可とし（null＝未公開）、インデックスも付けた
- `Article` モデルにスコープ `scope :published` を定義。`published_at` が null でなく、現在時刻以前のものだけを対象にする（`Article.published.order(published_at: :desc)` で使う）
- ストロングパラメータ `article_params`（`params.require(:article).permit(:title, :body, :published_at)`）でマスアサインメントを保護し、`Article.new(article_params)` / `update(article_params)` で保存する
- 一覧画面（`/articles`）は `Article.published.order(published_at: :desc)` で公開済みだけを表示。全件管理画面（`/articles/all`）はすべての記事を公開状態バッジ（公開済み / 公開予定 / 未公開）付きで表示する
- 編集画面（`edit` / `update`）、削除（`destroy`）、詳細（`show`）も DB-backed に変更し、既存のフォームを活かした
- 一覧画面にコレクション操作（`map` / `select`）の例を入れる：タイトル一覧の配列化と、本文が30文字以上の記事の抽出。Laravel版の `map` / `filter` と同じ内容
- モジュール4のバリデーション（title必須・最大100文字、body必須）を壊さず、422＋日本語エラーメッセージはそのまま残る
- 3グループのテストを追加：作成・更新・削除、公開スコープ（過去/未来/null/現在時刻ちょうどの境界値）、マスアサインメント（`id` など非許可項目は保存されない）。`bin/rails test` は 24 runs / 0 failures で通過

**Laravel との違いメモ**

- **スコープの定義場所と記法**。Laravel はモデルの `scopePublished(Builder $query): Builder` メソッド、`$fillable` はモデル側で許可属性を宣言。Rails はモデルの `scope :published, -> { ... }` でスコープを定義し、マスアサインメントの許可は**コントローラ側**の `params.require(:article).permit(...)`（ストロングパラメータ）で行う。「許可する属性」の置き場所が Laravel はモデル、Rails はコントローラ、というのが大きな違い
- **クエリの記法**。Laravel は `Article::published()->orderBy('published_at', 'desc')->get()`、Rails は `Article.published.order(published_at: :desc)`。どちらもメソッドチェーンで同じ形。Laravel の `whereNotNull` / `<= now()` は Rails の `where.not(published_at: nil)` / `published_at: ..Time.current`（`<=` で現在時刻を含める）に相当
- **コレクション操作**。Laravel の `$articles->map(...)->all()` / `$articles->filter(...)` は Rails の `@articles.map { ... }` / `@articles.select { ... }` に相当し、どちらも新しいコレクションを返す。`map` はタイトル一覧の配列化、`select` は本文30文字以上の抽出に使う
- **Model / FormRequest の役割分担**。Laravel は「バリデーションは FormRequest、マスアサインメント許可はモデルの `$fillable`」と分ける。Rails は「バリデーションはモデルの `validates`、マスアサインメント許可はコントローラの Strong Parameters」とする。Rails の `validates` は `Article.new` 時点で `valid?` / `errors` が使える
- **publish の判定**。Laravel は `now()`（Carbon）で `published_at <= now()` を判定。Rails は `Time.current`（タイムゾーン考慮）。境界値（現在時刻ちょうど）は `<=` なので含まれ、1秒後は含まれない。動作確認では `travel_to` で現在時刻を固定した

**つまずいた点・注意点**

- `articles` テーブルがモジュール4で既にあるので、「テーブル新規作成」ではなく `add_column :articles, :published_at, :datetime, null: true` のみ追加。マイグレーション名は `add_published_at_to_articles` とする（`create_articles_table` ではない）
- `published_at` は `form_with` の `form.datetime_field` で入力。`datetime-local` は `YYYY-MM-DDTHH:MM` 形式を返すが、Rails の datetime フィールドは自動で解釈して保存する
- `raw @article[:body]` はユーザー入力をそのまま出力するため XSS の原因。`<%= sanitize @article[:body] %>` に変更し、許可タグ（`<strong>`, `<em>` など）だけ残す
- Strong Parameters で許可しない属性（`id`, `created_at` など）はリクエストに混ざっていてもモデルへ代入されない。例外は出ず黙って捨てられるので、保存後の DB 値で確認する
- `bin/rails db:migrate` を忘れると `Article` モデルがあっても `published_at` 列が無く `ActiveRecord::StatementInvalid` になる
- テストは fixtures で既存の users/articles が1件ずつ入るため、`Article.count` は絶対値（0）ではなく前後の差分でアサートする
- 開発サーバーを起動して動作確認した後は `bin/rails runner "Article.delete_all"` で dev DB の作成データを消す

**手を動かす課題：Article モデルに CRUD と公開済みスコープを実装する**

**1. published_at 列を追加するマイグレーションを作成する**

```bash
bin/rails generate migration AddPublishedAtToArticles published_at:datetime:index
```

生成された `db/migrate/xxxx_add_published_at_to_articles.rb` は `null: true` を明示し、`published_at` に index を付ける。

```ruby
class AddPublishedAtToArticles < ActiveRecord::Migration[8.1]
  def change
    # 公開日時。null は「未公開」を表すので null 許可にする。
    add_column :articles, :published_at, :datetime, null: true
    # 公開済みスコープで published_at の条件検索をするため index を付ける。
    add_index :articles, :published_at
  end
end
```

```bash
bin/rails db:migrate
```

**2. Article モデルに `scope :published` を追加する（`app/models/article.rb`）**

```ruby
class Article < ApplicationRecord
  validates :title, presence: true, length: { maximum: 100 }
  validates :body, presence: true

  # 公開済みの記事だけを取り出すスコープ。
  # published_at が null（未公開）ではなく、現在時刻以前のものだけを対象にする。
  scope :published, -> { where.not(published_at: nil).where(published_at: ..Time.current) }
end
```

**3. ArticlesController を実 CRUD に変更する（`app/controllers/articles_controller.rb`）**

```ruby
class ArticlesController < ApplicationController
  def index
    @articles = Article.published.order(published_at: :desc)
    @titles = @articles.map { |article| article[:title] }
    @long_bodies = @articles.select { |article| article[:body].length >= 30 }
  end

  def all
    @articles = Article.order(published_at: :desc)
  end

  def new
    @article = Article.new
  end

  def create
    @article = Article.new(article_params)

    if @article.save
      redirect_to article_path(@article), notice: "記事を保存しました"
    else
      render :new, status: :unprocessable_content
    end
  end

  def show
    @article = Article.find(params[:id])
  end

  def edit
    @article = Article.find(params[:id])
  end

  def update
    @article = Article.find(params[:id])

    if @article.update(article_params)
      redirect_to article_path(@article), notice: "記事を更新しました"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    Article.find(params[:id]).destroy
    redirect_to articles_path, notice: "記事を削除しました"
  end

  private

  # Strong Parameters。記事フォームから受け取ってよい属性だけを許可する。
  # ここに無い属性（id や created_at など）はリクエストに混ざっていても
  # モデルへ代入されない。Laravel の $fillable（モデル側で許可する属性を宣言）
  # と同じ「許可する属性の制限」だが、Rails はコントローラ側、Laravel はモデル側で
  # 宣言するのが違い。
  def article_params
    params.require(:article).permit(:title, :body, :published_at)
  end
end
```

**4. ルートに管理画面用の `/articles/all` を追加する（`config/routes.rb`）**

```ruby
Rails.application.routes.draw do
  resources :users
  # 管理用の全件一覧。resources :articles より先に定義する。
  get "articles/all" => "articles#all"
  resources :articles
  ...
end
```

**5. ビューを作成／変更する**

- `app/views/articles/index.html.erb`：`Article.published.order(published_at: :desc)` を表示。`map` / `select` のコレクション操作例を追加
- `app/views/articles/all.html.erb`（新規）：全件一覧＋公開状態バッジ
- `app/views/articles/new.html.erb`：`form.datetime_field :published_at` を追加
- `app/views/articles/edit.html.erb`（新規）：編集フォーム
- `app/views/articles/show.html.erb`：DB-backed `@article` を表示。`<%= sanitize @article[:body] %>` と削除フォーム

**6. テストを追加する**

- `test/models/article_test.rb`：公開スコープ（過去/未来/null/現在時刻ちょうど/1秒後）
- `test/controllers/articles_controller_test.rb`：CRUD、スコープ、マスアサインメント、バリデーション、管理バッジ

```bash
bin/rails test
```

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

## ライセンス

この README は自由にご利用ください。
