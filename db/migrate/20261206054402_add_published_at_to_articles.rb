class AddPublishedAtToArticles < ActiveRecord::Migration[8.1]
  def change
    # 公開日時。null は「未公開」を表すので null 許可にする。
    add_column :articles, :published_at, :datetime, null: true
    # 公開済みスコープで published_at の条件検索をするため index を付ける。
    add_index :articles, :published_at
  end
end
