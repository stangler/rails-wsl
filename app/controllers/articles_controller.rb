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