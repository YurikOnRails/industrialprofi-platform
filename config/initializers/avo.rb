# config/initializers/avo.rb

Avo.configure do |config|
  config.root_path = '/avo' # Путь к админке
  # config.license_key = 'community' # Бесплатная версия (deprecated/removed in newer Community versions, but safe to ignore if not needed, or use 'community')
  # Avo 3+ doesn't strictly need license_key for community usually, but let's keep it clean.

  # === АВТОРИЗАЦИЯ ===
  # Указываем, как получить текущего пользователя (через CurrentAttributes или сессию)
  config.current_user_method = ->(*_args) { 
    # Поддержка кастомной аутентификации (Authentication concern)
    # Ищем сессию по подписанной куке session_id
    if cookies.signed[:session_id]
      user_session = Session.find_by(id: cookies.signed[:session_id])
      user_session&.user
    end
  }

  # === ЗАЩИТА ===
  # Пускаем только супер-админов
  config.authenticate_with do
    redirect_to main_app.root_path, alert: "Доступ запрещен" unless _current_user&.super_admin?
  end
  
  # Настройка меню
  config.main_menu = -> {
    section "Контент", icon: "book-open" do
      resource :roadmaps
      resource :skills 
    end
    
    section "Система", icon: "cog" do
      resource :users
      resource :organizations
    end
  }

  config.click_row_to_view_record = true
end
