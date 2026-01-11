Rails.application.routes.draw do
  # Монтируем Avo Engine (админ-панель)
  # Аутентификация и авторизация настроены в config/initializers/avo.rb
  mount Avo::Engine, at: Avo.configuration.root_path

  # Ресурсы организаций, сессий и паролей
  resources :organizations
  resource :session
  resources :passwords, param: :token

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # === ROADMAP ROUTES (Интерактивная дорожная карта программиста ПЛК) ===
  # Каталог всех дорожных карт (выбор профессии)
  get "roadmaps", to: "roadmaps#catalog", as: :roadmaps
  # Главная страница roadmap для PLC Developer
  get "plc-developer", to: "roadmaps#index", as: :plc_developer
  # Детали конкретного навыка (используется Turbo Frame для загрузки sidebar)
  get "plc-developer/skills/:key", to: "roadmaps#show", as: :plc_developer_skill

  # Динамический роут для остальных профессий (Show Roadmap for Profession)
  get "roadmaps/:profession_id", to: "roadmaps#show_profession", as: :profession_roadmap

  # Preview навыка для Turbo Frame sidebar
  get "skills/:id/preview", to: "roadmaps#preview", as: :skill_preview

  # === USER PROGRESS ROUTES (Отслеживание прогресса навыков) ===
  resources :user_progresses, only: [ :create, :destroy ] do
    member do
      patch :mark_completed  # Инженер отмечает "Изучено"
      patch :verify          # Менеджер подтверждает
      patch :reject          # Менеджер отклоняет
    end
  end

  # === DASHBOARD ROUTES (Личный кабинет пользователя) ===
  resource :dashboard, only: [ :show ]

  # === COMPETENCY MATRIX ROUTES (Матрица компетенций для менеджеров) ===
  resource :competency_matrix, only: [ :show ] do
    collection do
      get :certificates
    end

    member do
      get :find_experts
      post :create_competency
    end

    collection do
      patch "update_competency/:id", to: "competency_matrices#update_competency", as: :update_competency
    end
  end



  # Главная страница
  root "pages#home"
end
