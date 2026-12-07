Rails.application.routes.draw do
  resources :users
  # 管理用の全件一覧。resources :articles より先に定義する。
  get "articles/all" => "articles#all"
  resources :articles
  get "up" => "rails/health#show", as: :rails_health_check
end
