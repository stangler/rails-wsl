class ArticlesController < ApplicationController
  def index
    @articles = articles
  end

  def new
    render plain: "記事作成フォーム"
  end

  def create
    render plain: "記事を保存しました"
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
      { id: 1, title: "ERBの基本", body: "レイアウトは <strong>yield</strong> を使う" },
      { id: 2, title: "パーシャル", body: "<em>render layout</em> とブロックで部品化" },
      { id: 3, title: "制御構文", body: "each と if で繰り返しと分岐" }
    ]
  end
end

