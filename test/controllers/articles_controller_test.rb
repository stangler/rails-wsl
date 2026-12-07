require "test_helper"

class ArticlesControllerTest < ActionDispatch::IntegrationTest
  # --- 作成・更新・削除 ---

  test "creating an article stores it and shows it in the published list" do
    post articles_path, params: { article: { title: "ActiveRecord基礎", body: "マスアサインメントで保存する", published_at: 1.hour.ago } }

    article = Article.order(:id).last
    assert_redirected_to article_path(article)
    assert_equal "ActiveRecord基礎", article.title
    assert_equal "ActiveRecord基礎", Article.find(article.id).title

    get articles_path
    assert_response :success
    assert_match "ActiveRecord基礎", response.body
  end

  test "updating an article reflects the change in the list" do
    article = Article.create!(title: "古いタイトル", body: "本文", published_at: 1.hour.ago)

    patch article_path(article), params: { article: { title: "新しいタイトル", body: "更新された本文" } }

    assert_redirected_to article_path(article)
    assert_equal "新しいタイトル", article.reload.title
    assert_equal "更新された本文", article.body

    get articles_path
    assert_response :success
    assert_match "新しいタイトル", response.body
    assert_no_match "古いタイトル", response.body
  end

  test "deleting an article removes it from the list" do
    article = Article.create!(title: "消す記事", body: "本文", published_at: 1.hour.ago)

    delete article_path(article)

    assert_redirected_to articles_path
    assert_not Article.exists?(article.id)

    get articles_path
    assert_response :success
    assert_no_match "消す記事", response.body
  end

  test "creating an article requires a title and a body" do
    count_before = Article.count

    post articles_path, params: { article: { title: "", body: "" } }

    assert_response :unprocessable_content
    assert_equal count_before, Article.count
  end

  test "creating an article rejects a title longer than 100 characters" do
    count_before = Article.count

    post articles_path, params: { article: { title: "あ" * 101, body: "本文" } }

    assert_response :unprocessable_content
    assert_equal count_before, Article.count
  end

  test "updating an article with invalid attributes re-renders the edit form" do
    article = Article.create!(title: "元のタイトル", body: "本文", published_at: 1.hour.ago)

    patch article_path(article), params: { article: { title: "", body: "本文" } }

    assert_response :unprocessable_content
    assert_equal "元のタイトル", article.reload.title
  end

  # --- 公開スコープ ---

  test "published list shows only published articles" do
    Article.create!(title: "公開済みの記事", body: "本文", published_at: 1.day.ago)
    Article.create!(title: "公開予定の記事", body: "本文", published_at: 1.day.from_now)
    Article.create!(title: "未公開の記事", body: "本文", published_at: nil)

    get articles_path

    assert_response :success
    assert_match "公開済みの記事", response.body
    assert_no_match "公開予定の記事", response.body
    assert_no_match "未公開の記事", response.body
  end

  test "admin list shows every article with a status badge" do
    Article.create!(title: "公開済みの記事", body: "本文", published_at: 1.day.ago)
    Article.create!(title: "公開予定の記事", body: "本文", published_at: 1.day.from_now)
    Article.create!(title: "未公開の記事", body: "本文", published_at: nil)

    get articles_all_path

    assert_response :success
    assert_match "公開済みの記事", response.body
    assert_match "公開予定の記事", response.body
    assert_match "未公開の記事", response.body
    assert_match "公開済み", response.body
    assert_match "公開予定", response.body
    assert_match "未公開", response.body
  end

  # --- マスアサインメント ---

  test "creating an article ignores attributes that are not permitted" do
    post articles_path, params: { article: { title: "マスアサインメント", body: "本文", id: 9999, created_at: "2000-01-01 00:00:00" } }

    article = Article.order(:id).last
    assert_redirected_to article_path(article)
    assert_not_equal 9999, article.id
    assert_equal "マスアサインメント", article.title
    assert_operator article.created_at, :>, 2000.year.ago + 1.day
  end

  test "updating an article ignores attributes that are not permitted" do
    article = Article.create!(title: "元のタイトル", body: "本文", published_at: 1.hour.ago)

    patch article_path(article), params: { article: { title: "新しいタイトル", body: "更新された本文", id: 9999 } }

    assert_equal "新しいタイトル", article.reload.title
    assert_not_equal 9999, article.id
  end

  test "creating an article does not store a permitted but unlisted column" do
    post articles_path, params: { article: { title: "外部キー付き", body: "本文", id: 9999 } }

    assert_not Article.exists?(9999)
  end
end
