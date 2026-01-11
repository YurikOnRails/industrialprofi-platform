# Контроллер для отображения интерактивной дорожной карты программиста ПЛК
class RoadmapsController < ApplicationController
  # Разрешаем неавторизованный доступ к просмотру карты
  allow_unauthenticated_access

  # GET /roadmaps
  # Каталог всех дорожных карт (выбор профессии)
  def catalog
    # Кэшируем страницу в браузере на 5 минут, чтобы разгрузить сервер от Turbo-запросов
    expires_in 5.minutes, public: true
    # Здесь можно добавить логику для загрузки доступных карт из БД
    # Пока статический контент
  end

  # GET /plc-developer
  # Отображает основную страницу с SVG-картой для ПЛК программиста
  def index
    # Загружаем все навыки для передачи в JS
    @skill_nodes = Skill.all
  end

  # GET /plc-developer/skills/:key
  # Возвращает детальную информацию о конкретном навыке через Turbo Frame
  def show
    # Ищем навык по ключу (например 'modbus')
    @skill_node = Skill.find_by!(key: params[:key])

    # Рендерим только паршел для Turbo Frame (без layout)
    render partial: "skill_details", locals: { skill: @skill_node }
  rescue ActiveRecord::RecordNotFound
    # Если навык не найден, показываем заглушку
    render partial: "skill_not_found", status: :not_found
  end

  # GET /roadmaps/:profession_id
  # Показ интерактивной дорожной карты профессии (Cytoscape.js)
  def show_profession
    @profession_id = params[:profession_id]

    if @profession_id == "plc-developer"
      redirect_to plc_developer_path
      return
    end

    # Пробуем найти Roadmap в БД по slug
    @roadmap = Roadmap.find_by(slug: @profession_id)

    if @roadmap
      # Roadmap найден в БД — используем GraphBuilder для Cytoscape
      @graph_data = Roadmaps::GraphBuilder.new(Current.user, @roadmap).call
      @use_cytoscape = true
    else
      # Roadmap не найден — используем моковые данные (Timeline style)
      @roadmap_data = get_mockup_data(@profession_id)
      @use_cytoscape = false
    end

    # Кэшируем результат на 5 минут
    expires_in 5.minutes, public: Current.user.blank?
  end

  # GET /skills/:id/preview
  # Возвращает детали навыка для Turbo Frame sidebar
  def preview
    @skill = Skill.find(params[:id])
    @user_progress = Current.user&.user_progresses&.find_by(skill_id: @skill.id)

    render partial: "skill_preview", locals: { skill: @skill, user_progress: @user_progress }
  rescue ActiveRecord::RecordNotFound
    render partial: "skill_not_found", status: :not_found
  end

  private

  def get_mockup_data(profession_id)
    # Общие данные
    common_structure = [
      {
        title: "Введение в профессию",
        description: "<p>Роль специалиста на современном предприятии. Обязанности, карьерный трек и техника безопасности.</p>",
        status: "done",
        resources: [ { title: "Видео-лекция", url: "#" } ]
      }
    ]

    case profession_id
    when "industrial-electrician"
      {
        title: "Промышленный электрик",
        description: "Мастер по монтажу, обслуживанию и ремонту электрооборудования.",
        steps: [
          { title: "Основы электротехники", description: "<p>Закон Ома, Кирхгофа. Мощность, ток, напряжение. Переменный и постоянный ток.</p>", status: "done" },
          { title: "Чтение электросхем", description: "<p>Условные графические обозначения (УГО). Принципиальные, монтажные и однолинейные схемы.</p>", status: "done" },
          { title: "Электробезопасность", description: "<p>Группы допуска (II-V). Средства индивидуальной защиты (СИЗ). Заземление и зануление.</p>", status: "in_progress" },
          { title: "Монтажный инструмент", description: "<p>Работа с мультиметром, мегаомметром. Обжим наконечников, маркировка проводов, работа с шинами.</p>", status: "pending" },
          { title: "Пускорегулирующая аппаратура", description: "<p>Контакторы, автоматические выключатели, УЗО, тепловые реле. Принцип действия и выбор номинала.</p>", status: "pending" },
          { title: "Электродвигатели", description: "<p>Асинхронные двигатели с короткозамкнутым ротором. Схемы подключения «Звезда» и «Треугольник». Поиск неисправностей.</p>", status: "pending" },
          { title: "Частотные преобразователи (ПЧ)", description: "<p>Базовая настройка ПЧ для управления скоростью двигателя (Danfoss, Schneider, Delta).</p>", status: "pending" }
        ]
      }
    when "safety-engineer"
      {
        title: "Специалист по Охране Труда",
        description: "Обеспечение безопасности на производстве.",
        steps: common_structure + [
          { title: "Законодательная база", description: "<p>Трудовой кодекс РФ. Приказы Минтруда. Ответственность работодателя и работника.</p>", status: "in_progress" },
          { title: "Спецоценка условий труда (СОУТ)", description: "<p>Классы вредности. Компенсации и льготы.</p>", status: "pending" },
          { title: "Расследование несчастных случаев", description: "<p>Порядок действий, оформление акта Н-1.</p>", status: "pending" }
        ]
      }
    else
      # Дефолтная заглушка
      {
        title: profession_id.humanize.titleize,
        description: "Эта дорожная карта находится в активной разработке методистами.",
        steps: common_structure + [
          { title: "Базовый модуль", description: "<p>Изучение основных понятий и терминологии.</p>", status: "pending" },
          { title: "Профессиональный модуль", description: "<p>Углубленное изучение технологий.</p>", status: "pending" }
        ]
      }
    end
  end
end
