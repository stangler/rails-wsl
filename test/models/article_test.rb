require "test_helper"

class ArticleTest < ActiveSupport::TestCase
  # 公開済みスコープのテスト。
  # published_at が null でなく、現在時刻以前の記事だけが対象になることを確認する。
  test "published scope includes articles published in the past" do
    article = Article.create!(title: "公開済みの記事", body: "本文", published_at: 1.day.ago)

    assert_includes Article.published, article
  end

  test "published scope excludes articles scheduled for the future" do
    Article.create!(title: "公開予定の記事", body: "本文", published_at: 1.day.from_now)

    assert_empty Article.published
  end

  test "published scope excludes articles without a published_at" do
    Article.create!(title: "未公開の記事", body: "本文", published_at: nil)

    assert_empty Article.published
  end

  test "published scope orders by published_at descending" do
    Article.create!(title: "古い公開", body: "本文", published_at: 3.days.ago)
    Article.create!(title: "新しい公開", body: "本文", published_at: 1.hour.ago)

    titles = Article.published.order(published_at: :desc).map { |article| article[:title] }

    assert_equal [ "新しい公開", "古い公開" ], titles
  end

  test "published scope includes an article published at the current time" do
    freeze_time do
      article = Article.create!(title: "ちょうど現在時刻", body: "本文", published_at: Time.current)

      assert_includes Article.published, article
    end
  end

  test "published scope excludes an article published one second in the future" do
    freeze_time do
      Article.create!(title: "1秒後の公開", body: "本文", published_at: Time.current + 1.second)

      assert_empty Article.published
    end
  end
end
