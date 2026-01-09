# config/initializers/avo.rb

Avo.configure do |config|
  # Путь к админке
  config.root_path = "/avo"
  
  # === АВТОРИЗАЦИЯ ===
  # Используем Current.user для получения текущего пользователя
  # Это работает с вашей кастомной системой аутентификации
  config.current_user_method do
    Current.user
  end

  # === ЗАЩИТА ===
  # Пускаем только супер-админов
  config.authenticate do
    # Редирект на главную если пользователь не авторизован или не супер-админ
    unless current_user&.super_admin?
      redirect_to main_app.root_path, alert: "Доступ запрещен"
    end
  end

  # === НАСТРОЙКА ГЛАВНОЙ СТРАНИЦЫ ===
  # По умолчанию открываем список пользователей
  config.home_path = -> { avo.resources_users_path }

  # === МЕНЮ НАВИГАЦИИ ===
  config.main_menu = lambda {
    section "Контент", icon: "heroicons/outline/book-open" do
      resource :roadmaps
      resource :topics
      resource :skills
    end

    section "Система", icon: "heroicons/outline/cog" do
      resource :users
      resource :organizations
    end
  }

  # === ДОПОЛНИТЕЛЬНЫЕ НАСТРОЙКИ ===
  # Кликабельные строки для быстрого просмотра
  config.click_row_to_view_record = true
  
  # ID ссылки на ресурс
  config.id_links_to_resource = true
  
  # Количество элементов на странице
  config.per_page = 24
  config.per_page_steps = [12, 24, 48, 96]
  
  # === BRANDING ===
  # Если хотите кастомные логотипы, раскомментируйте и добавьте файлы в app/assets/images/
  # config.branding = {
  #   colors: {
  #     background: "248 246 242",
  #     100 => "#CEE7F8",
  #     400 => "#399EE5",
  #     500 => "#0886DE",
  #     600 => "#066BB2",
  #   },
  #   chart_colors: ["#0B8AE2", "#34C683", "#2AB1EE", "#34C6A8"],
  #   logo: "/logo.png",
  #   logomark: "/logomark.png",
  #   placeholder: "/placeholder.svg",
  #   favicon: "/favicon.ico"
  # }
end
