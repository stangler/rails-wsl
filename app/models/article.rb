class Article < ApplicationRecord
  validates :title, presence: true, length: { maximum: 100 }
  validates :body, presence: true

  # 公開済みの記事だけを取り出すスコープ。
  # published_at が null（未公開）ではなく、現在時刻以前のものだけを対象にする。
  # スコープは呼び出したクエリにだけ効く（例: Article.published.order(published_at: :desc)）ため、
  # 管理画面などで全件を取りたいときはスコープを使わずにクエリを書く。
  scope :published, -> { where.not(published_at: nil).where(published_at: ..Time.current) }
end
