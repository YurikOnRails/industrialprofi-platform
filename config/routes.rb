Rails.application.routes.draw do
  # Test route для проверки React + Inertia
  get '/test-react', to: 'test#show'
  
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

  # === ROADMAP ROUTES (Интерактивная дорожная карта с React Flow) ===
  resources :roadmaps, only: [], param: :slug do
    collection do
      get :catalog  # GET /roadmaps/catalog - каталог всех карт
    end
    
    member do
      get :edit_layout  # GET /roadmaps/:id/edit_layout - визуальный редактор позиций (admin)
      patch :update_positions  # PATCH /roadmaps/:id/update_positions - сохранение позиций
    end
  end
  
  # Главная страница конкретной roadmap
  get "roadmaps/:slug", to: "roadmaps#show", as: :roadmap


  # === USER PROGRESS ROUTES (Отслеживание прогресса навыков) ===
  resources :user_progresses, only: [ :create, :destroy ] do
    member do
      patch :mark_completed  # Инженер отмечает "Изучено"
      patch :verify          # Менеджер подтверждает
      patch :reject          # Менеджер отклоняет
    end
  end



  # Главная страница
  root "pages#home"
end
