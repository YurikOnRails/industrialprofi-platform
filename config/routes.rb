Rails.application.routes.draw do
  # ╔═══════════════════════════════════════════════════════════════════════════╗
  # ║ ADMIN                                                                     ║
  # ╚═══════════════════════════════════════════════════════════════════════════╝
  mount Avo::Engine, at: Avo.configuration.root_path

  # ╔═══════════════════════════════════════════════════════════════════════════╗
  # ║ AUTH                                                                      ║
  # ╚═══════════════════════════════════════════════════════════════════════════╝
  resource  :session
  resources :passwords, param: :token
  resources :organizations

  # ╔═══════════════════════════════════════════════════════════════════════════╗
  # ║ PUBLIC                                                                    ║
  # ╚═══════════════════════════════════════════════════════════════════════════╝
  root "pages#home"
  get "up" => "rails/health#show", as: :rails_health_check

  # ╔═══════════════════════════════════════════════════════════════════════════╗
  # ║ ROADMAPS (Дорожные карты профессий)                                       ║
  # ╚═══════════════════════════════════════════════════════════════════════════╝
  get "roadmaps",                to: "roadmaps#catalog",         as: :roadmaps
  get "roadmaps/:profession_id", to: "roadmaps#show_profession", as: :profession_roadmap
  get "skills/:id/preview",      to: "roadmaps#preview",         as: :skill_preview

  # ╔═══════════════════════════════════════════════════════════════════════════╗
  # ║ MY (Личный кабинет сотрудника)                                            ║
  # ╚═══════════════════════════════════════════════════════════════════════════╝
  resource :dashboard, only: [ :show ]

  namespace :my do
    resources :permits, only: [ :index, :new, :create, :edit, :update, :destroy ]  # UC-6
  end

  resources :user_progresses, only: [ :create, :destroy ] do
    member do
      patch :mark_completed   # Сотрудник: "Изучил"
      patch :verify           # Руководитель: подтвердить
      patch :reject           # Руководитель: отклонить
    end
  end

  # ╔═══════════════════════════════════════════════════════════════════════════╗
  # ║ MANAGER (Матрица компетенций)                                             ║
  # ╚═══════════════════════════════════════════════════════════════════════════╝
  resource :competency_matrix, only: [ :show ] do
    get   :certificates,    on: :collection
    get   :find_experts,    on: :member
    post  :create_competency, on: :member
    patch "update_competency/:id", to: "competency_matrices#update_competency",
                                   as: :update_competency, on: :collection
  end
end
