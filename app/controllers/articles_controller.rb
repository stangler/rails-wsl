class ArticlesController < ApplicationController
  # 公開済みの記事だけを表示する一覧。
  def index
    @articles = Article.published.order(published_at: :desc)
    @titles = @articles.map { |article| article[:title] }
    @long_bodies = @articles.select { |article| article[:body].length >= 30 }
  end

  # 管理用の全件一覧。公開済みかどうかを区別して表示する。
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
