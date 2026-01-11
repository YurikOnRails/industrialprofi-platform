# Seed данные для интерактивной дорожной карты программиста ПЛК
# Запуск: rails db:seed

puts "🌱 Начинаем заполнение базы данных..."

# ========================================
# 1️⃣  СОЗДАНИЕ ПОЛЬЗОВАТЕЛЕЙ
# ========================================
puts "\n👤 Создаем пользователей..."

# Очищаем старые данные (опционально, раскомментируйте при необходимости)
# User.destroy_all
# Organization.destroy_all
# puts "🗑️  Очищены старые данные пользователей и организаций"

# Создаем тестовых пользователей
users_data = [
  {
    email: 'admin@industrialprofi.com',
    password: 'password123',
    role_description: 'Менеджер компании (admin)'
  },
  {
    email: 'engineer@example.com',
    password: 'password123',
    role_description: 'Инженер (member)'
  },
  {
    email: 'manager@factory.com',
    password: 'password123',
    role_description: 'Менеджер завода (admin)'
  },
  {
    email: 'student@test.com',
    password: 'password123',
    role_description: 'Свободный агент (без организации)'
  },
  {
    email: 'freelancer@example.com',
    password: 'password123',
    role_description: 'Фрилансер'
  }
]

created_users = []

users_data.each do |user_data|
  user = User.find_or_initialize_by(email_address: user_data[:email])

  if user.new_record?
    user.password = user_data[:password]
    user.password_confirmation = user_data[:password]

    if user.save
      created_users << user
      puts "  ✅ Создан: #{user.email_address} — #{user_data[:role_description]}"
      puts "     🔑 Пароль: #{user_data[:password]}"
    else
      puts "  ❌ Ошибка создания #{user_data[:email]}: #{user.errors.full_messages.join(', ')}"
    end
  else
    created_users << user
    puts "  ⏭️  Уже существует: #{user.email_address}"
  end
end

# ========================================
# 2️⃣  СОЗДАНИЕ ОРГАНИЗАЦИЙ
# ========================================
puts "\n🏢 Создаем организации..."

organizations_data = [
  {
    name: 'ООО "ПромАвтоматика"',
    inn: '7701234567',
    tier: 2  # Pro тариф
  },
  {
    name: 'АО "ЗаводЭнерго"',
    inn: '7702345678',
    tier: 3  # Enterprise тариф
  },
  {
    name: 'ИП Иванов (Фриланс)',
    inn: '503456789012',
    tier: 1  # Базовый тариф
  }
]

created_organizations = []

organizations_data.each do |org_data|
  org = Organization.find_or_initialize_by(name: org_data[:name])

  if org.new_record?
    org.inn = org_data[:inn]
    org.tier = org_data[:tier]
    org.paid_until = 1.year.from_now  # Оплачено на год вперед

    if org.save
      created_organizations << org
      puts "  ✅ Создана: #{org.name} (ИНН: #{org.inn}, Tier: #{org.tier})"
    else
      puts "  ❌ Ошибка создания организации: #{org.errors.full_messages.join(', ')}"
    end
  else
    created_organizations << org
    puts "  ⏭️  Уже существует: #{org.name}"
  end
end

# ========================================
# 3️⃣  СОЗДАНИЕ ЧЛЕНСТВ (MEMBERSHIPS) — НОВАЯ СХЕМА
# ========================================
puts "\n🔗 Связываем пользователей с организациями (упрощенная схема: admin/member)..."

# Находим пользователей
admin_user = User.find_by(email_address: 'admin@industrialprofi.com')
engineer_user = User.find_by(email_address: 'engineer@example.com')
manager_user = User.find_by(email_address: 'manager@factory.com')
freelancer_user = User.find_by(email_address: 'freelancer@example.com')
# student@test.com остается свободным агентом (без организации)

# Находим организации
prom_org = Organization.find_by(name: 'ООО "ПромАвтоматика"')
factory_org = Organization.find_by(name: 'АО "ЗаводЭнерго"')
freelance_org = Organization.find_by(name: 'ИП Иванов (Фриланс)')

# Создаем членства по НОВОЙ схеме
memberships_data = [
  # admin@industrialprofi.com = admin (менеджер) в ПромАвтоматике
  { user: admin_user, organization: prom_org, role: :admin },

  # engineer@example.com = member (инженер) в ПромАвтоматике
  { user: engineer_user, organization: prom_org, role: :member },

  # manager@factory.com = admin (менеджер) на ЗаводЭнерго
  { user: manager_user, organization: factory_org, role: :admin },

  # admin@industrialprofi.com также консультирует завод как member
  { user: admin_user, organization: factory_org, role: :member },

  # freelancer@example.com = admin своего ИП
  { user: freelancer_user, organization: freelance_org, role: :admin }
]

memberships_data.each do |membership_data|
  next unless membership_data[:user] && membership_data[:organization]

  membership = Membership.find_or_initialize_by(
    user: membership_data[:user],
    organization: membership_data[:organization]
  )

  if membership.new_record?
    membership.role = membership_data[:role]

    if membership.save
      puts "  ✅ #{membership_data[:user].email_address} → #{membership_data[:organization].name} (#{membership_data[:role]})"
    else
      puts "  ❌ Ошибка: #{membership.errors.full_messages.join(', ')}"
    end
  else
    puts "  ⏭️  Уже существует: #{membership_data[:user].email_address} в #{membership_data[:organization].name}"
  end
end

puts "\n" + "="*60
puts "📊 СТАТИСТИКА (УПРОЩЕННАЯ СХЕМА):"
puts "="*60
puts "Всего пользователей: #{User.count}"
puts "Всего организаций: #{Organization.count}"
puts "Всего членств: #{Membership.count}"
puts "Свободных агентов: #{User.all.select(&:free_agent?).count}"
puts ""
puts "👥 Учетные данные для входа:"
puts "-" * 60
puts "1. Менеджер компании (admin):"
puts "   Email: admin@industrialprofi.com"
puts "   Пароль: password123"
puts "   Роль: Admin в 'ООО ПромАвтоматика', Member на 'ЗаводЭнерго'"
puts ""
puts "2. Менеджер завода (admin):"
puts "   Email: manager@factory.com"
puts "   Пароль: password123"
puts "   Роль: Admin в 'АО ЗаводЭнерго'"
puts ""
puts "3. Инженер (member):"
puts "   Email: engineer@example.com"
puts "   Пароль: password123"
puts "   Роль: Member в 'ООО ПромАвтоматика'"
puts ""
puts "4. Фрилансер (admin своего ИП):"
puts "   Email: freelancer@example.com"
puts "   Пароль: password123"
puts "   Роль: Admin в 'ИП Иванов (Фриланс)'"
puts ""
puts "5. Свободный агент (студент):"
puts "   Email: student@test.com"
puts "   Пароль: password123"
puts "   Роль: Нет организации (free agent)"
puts "="*60
puts ""

# ========================================
# 4️⃣  СОЗДАНИЕ НАВЫКОВ (SKILLS)
# ========================================
puts "\n🎯 Создаем навыки для дорожной карты..."

# Очищаем старые данные (опционально, раскомментируйте если нужно)
# Skill.destroy_all
# puts "🗑️  Очищены старые данные"

# Массив навыков для roadmap
skills_data = [
  {
    key: 'basics',
    title: 'Основы автоматизации',
    category: 'basics',
    difficulty: 1,
    estimated_hours: 20,
    content: <<~HTML
      <h2>Фундамент профессии программиста ПЛК</h2>
      <p>Понимание принципов управления — это первый шаг в освоении программирования промышленных контроллеров. На этом этапе вы изучите:</p>
      <ul>
        <li><strong>Разомкнутые и замкнутые системы управления</strong> — в чем разница и где применяются</li>
        <li><strong>Обратная связь</strong> — как контроллер получает данные от процесса</li>
        <li><strong>Дискретные и аналоговые сигналы</strong> — типы входов и выходов ПЛК</li>
        <li><strong>Базовые понятия АСУ ТП</strong> — автоматизированные системы управления технологическими процессами</li>
      </ul>
      <p><em>Этот этап обычно занимает 2-4 недели интенсивного обучения.</em></p>
    HTML
  },
  {
    key: 'hardware',
    title: 'Аппаратное обеспечение ПЛК',
    category: 'basics',
    difficulty: 2,
    estimated_hours: 30,
    content: <<~HTML
      <h2>Изучение "железа"</h2>
      <p>ПЛК — это не магия, это конкретное оборудование со своей архитектурой. Вы узнаете:</p>
      <ul>
        <li><strong>Процессорные модули (CPU)</strong> — мозг контроллера, выполняющий вашу программу</li>
        <li><strong>Модули ввода-вывода (I/O)</strong> — как ПЛК взаимодействует с датчиками и исполнительными механизмами</li>
        <li><strong>Корзины расширения</strong> — масштабирование системы под большие проекты</li>
        <li><strong>Блоки питания и заземление</strong> — безопасность и надежность</li>
      </ul>
      <p>Важно уметь читать электрические схемы и понимать, какие сигналы приходят на входы ПЛК.</p>
    HTML
  },
  {
    key: 'iec',
    title: 'Языки стандарта МЭК 61131-3',
    category: 'languages',
    difficulty: 3,
    estimated_hours: 60,
    content: <<~HTML
      <h2>Международный стандарт программирования ПЛК</h2>
      <p>Стандарт <strong>МЭК 61131-3</strong> описывает 5 языков программирования для промышленных контроллеров. Освоив их, вы сможете работать с любым производителем ПЛК:</p>
      <ul>
        <li><strong>LD (Ladder Diagram)</strong> — релейная логика, самый популярный язык</li>
        <li><strong>FBD (Function Block Diagram)</strong> — программирование функциональными блоками</li>
        <li><strong>ST (Structured Text)</strong> — процедурный язык, похожий на Pascal</li>
        <li><strong>IL (Instruction List)</strong> — низкоуровневый ассемблероподобный язык (устаревает)</li>
        <li><strong>SFC (Sequential Function Chart)</strong> — последовательные схемы для сложных процессов</li>
      </ul>
      <p>Большинство проектов используют комбинацию LD и ST.</p>
    HTML
  },
  {
    key: 'ide',
    title: 'Среды разработки (IDE)',
    category: 'ide',
    difficulty: 2,
    estimated_hours: 40,
    content: <<~HTML
      <h2>Инструменты для написания кода</h2>
      <p>Каждый производитель ПЛК предоставляет свою среду разработки. Основные:</p>
      <ul>
        <li><strong>TIA Portal (Siemens)</strong> — самая популярная IDE в мире, используется на 70% предприятий в Европе</li>
        <li><strong>Studio 5000 (Rockwell/Allen-Bradley)</strong> — стандарт для Северной Америки</li>
        <li><strong>CODESYS</strong> — универсальная среда для российских (Овен, Болид) и европейских контроллеров (Wago, Beckhoff)</li>
      </ul>
      <p>Начинайте с той IDE, которая используется на вашем предприятии или в учебном центре.</p>
    HTML
  },
  {
    key: 'modbus',
    title: 'Modbus RTU / TCP',
    category: 'protocols',
    difficulty: 3,
    estimated_hours: 25,
    content: <<~HTML
      <h2>Самый популярный протокол в промышленности</h2>
      <p><strong>Modbus</strong> — это открытый протокол связи, который используется повсеместно для обмена данными между ПЛК, датчиками и SCADA-системами.</p>

      <h3>📡 Modbus RTU (последовательный интерфейс)</h3>
      <ul>
        <li>Работает через <strong>RS-485</strong> (двухпроводная линия)</li>
        <li>Важно настроить: скорость (Baud Rate), четность (Parity), стоп-биты</li>
        <li>Используется в локальных сетях на расстоянии до 1200 метров</li>
      </ul>

      <h3>🌐 Modbus TCP (Ethernet)</h3>
      <ul>
        <li>Использует стандартный <strong>Ethernet</strong> и IP-адреса</li>
        <li>Порт по умолчанию: <code>502</code></li>
        <li>Позволяет подключаться к устройствам через локальную сеть или интернет</li>
      </ul>

      <h3>🛠️ Инструменты для тестирования</h3>
      <ul>
        <li><a href="https://www.modbustools.com/modbus_poll.html" target="_blank">Modbus Poll</a> — симулятор Master устройства</li>
        <li><a href="https://www.wireshark.org/" target="_blank">Wireshark</a> — анализатор трафика для отладки Modbus TCP</li>
      </ul>

      <p><em>💡 90% промышленных объектов используют Modbus. Это must-have навык!</em></p>
    HTML
  },
  {
    key: 'protocols',
    title: 'Промышленные сети и протоколы',
    category: 'protocols',
    difficulty: 4,
    estimated_hours: 50,
    content: <<~HTML
      <h2>Как устройства общаются между собой</h2>
      <p>Кроме Modbus, существуют и другие протоколы для промышленной автоматизации:</p>
      <ul>
        <li><strong>PROFINET</strong> — от Siemens, используется в автомобильной промышленности</li>
        <li><strong>EtherNet/IP</strong> — от Rockwell, стандарт для Северной Америки</li>
        <li><strong>PROFIBUS</strong> — устаревающий, но всё ещё используется на старых установках</li>
        <li><strong>OPC UA</strong> — современный стандарт для Индустрии 4.0 и IoT</li>
      </ul>
      <p>Изучите хотя бы один протокол глубоко, остальные поймете по аналогии.</p>
    HTML
  },
  {
    key: 'advanced',
    title: 'Продвинутые функции и интеграция',
    category: 'advanced',
    difficulty: 5,
    estimated_hours: 80,
    content: <<~HTML
      <h2>Переход на следующий уровень</h2>
      <p>После освоения базовых навыков, можно углубиться в специализированные области:</p>

      <h3>🎛️ ПИД-регулирование</h3>
      <p>Автоматическое управление температурой, давлением, уровнем жидкости. Используется в химической промышленности, энергетике, пищевой индустрии.</p>

      <h3>🛡️ Safety ПЛК (Контроллеры безопасности)</h3>
      <p>Системы, отвечающие за безопасность людей. Требуют сертификации по стандартам SIL (Safety Integrity Level). Зарплаты выше на 30-50%.</p>

      <h3>🖥️ HMI/SCADA интеграция</h3>
      <p>Создание графических интерфейсов для операторов. Связывание ПЛК с системами визуализации (WinCC, FactoryTalk, Zenon).</p>

      <p><strong>Совет:</strong> Выберите одну специализацию и станьте в ней экспертом — это ваша дорога к высокой зарплате и интересным проектам.</p>
    HTML
  }
]

# Создаем навыки
skills_data.each do |skill_data|
  skill = Skill.find_or_initialize_by(key: skill_data[:key])
  skill.title = skill_data[:title]
  skill.content = skill_data[:content]
  skill.category = skill_data[:category]
  skill.difficulty = skill_data[:difficulty]
  skill.estimated_hours = skill_data[:estimated_hours]

  if skill.save
    puts "✅ Создан/обновлен навык: #{skill.title} (#{skill.key}) — сложность: #{skill.difficulty}, ~#{skill.estimated_hours}ч"
  else
    puts "❌ Ошибка при создании навыка #{skill_data[:key]}: #{skill.errors.full_messages.join(', ')}"
  end
end

puts "\n🎉 Готово! Создано #{Skill.count} навыков."

# ========================================
# 5️⃣  СОЗДАНИЕ РОАДМАПОВ И ТОПИКОВ
# ========================================
puts "\n🗺️  Создаем роадмапы и топики..."

# Создаем роадмап для PLC Developer (старый)
plc_roadmap = Roadmap.find_or_create_by!(slug: 'plc-developer') do |r|
  r.title = 'Инженер АСУ ТП'
  r.description = 'Дорожная карта для программиста промышленных контроллеров'
end

# 🆕 Создаем роадмап для PLC Programmer (для Cytoscape)
plc_programmer_roadmap = Roadmap.find_or_create_by!(slug: 'plc-programmer') do |r|
  r.title = 'Программист ПЛК'
  r.description = 'Интерактивная дорожная карта для освоения программирования промышленных контроллеров с нуля до профессионала'
end
puts "  ✅ Роадмап: #{plc_programmer_roadmap.title} (#{plc_programmer_roadmap.slug})"

# Другие роадмапы
[
  { slug: 'scada-engineer', title: 'SCADA Инженер', description: 'Разработка систем визуализации и управления' },
  { slug: 'asu-tp-engineer', title: 'Инженер АСУ ТП', description: 'Комплексная автоматизация технологических процессов' },
  { slug: 'chief-power-engineer', title: 'Главный Энергетик', description: 'Управление энергетическим хозяйством предприятия' }
].each do |roadmap_data|
  Roadmap.find_or_create_by!(slug: roadmap_data[:slug]) do |r|
    r.title = roadmap_data[:title]
    r.description = roadmap_data[:description]
  end
  puts "  ✅ Роадмап: #{roadmap_data[:title]}"
end

# Создаем топики
topics_data = [
  { title: 'Основы', slug: 'basics', position: 1 },
  { title: 'Языки программирования', slug: 'languages', position: 2 },
  { title: 'Среды разработки', slug: 'ide', position: 3 },
  { title: 'Промышленные протоколы', slug: 'protocols', position: 4 },
  { title: 'Продвинутый уровень', slug: 'advanced', position: 5 }
]

topics_data.each do |topic_data|
  topic = Topic.find_or_create_by!(roadmap: plc_roadmap, slug: topic_data[:slug]) do |t|
    t.title = topic_data[:title]
    t.position = topic_data[:position]
  end
  puts "  ✅ Топик: #{topic.title}"
end

# Привязываем навыки к топикам И к роадмапу plc-programmer
skill_topic_mapping = {
  'basics' => 'basics',
  'hardware' => 'basics',
  'iec' => 'languages',
  'ide' => 'ide',
  'modbus' => 'protocols',
  'protocols' => 'protocols',
  'advanced' => 'advanced'
}

skill_topic_mapping.each do |skill_key, topic_slug|
  skill = Skill.find_by(key: skill_key)
  topic = Topic.find_by(roadmap: plc_roadmap, slug: topic_slug)

  if skill && topic
    # Привязываем к topic и roadmap
    skill.update(topic: topic, roadmap_id: plc_programmer_roadmap.id)
    puts "  🔗 Навык '#{skill.title}' → Топик '#{topic.title}' → Roadmap '#{plc_programmer_roadmap.slug}'"
  end
end

# 🆕 Создаем дополнительный навык для полноты графа
extra_skill = Skill.find_or_initialize_by(key: 'scada')
extra_skill.assign_attributes(
  title: 'Основы SCADA систем',
  category: 'scada',
  difficulty: 3,
  estimated_hours: 40,
  content: '<h2>Системы визуализации</h2><p>Изучение основ SCADA систем для мониторинга и управления процессами.</p>',
  roadmap_id: plc_programmer_roadmap.id
)
extra_skill.save!
puts "  ✅ Создан навык: #{extra_skill.title}"

# ========================================
# 5.5️⃣  СОЗДАНИЕ ЗАВИСИМОСТЕЙ МЕЖДУ НАВЫКАМИ (ДЛЯ CYTOSCAPE)
# ========================================
puts "\n🔗 Создаем зависимости между навыками для графа..."

# Очищаем старые зависимости
SkillDependency.destroy_all

# Определяем структуру зависимостей (from -> to)
skill_dependencies_data = [
  # Основы -> Железо
  { from: 'basics', to: 'hardware', kind: 'required' },
  # Железо -> Языки МЭК
  { from: 'hardware', to: 'iec', kind: 'required' },
  # Железо -> IDE
  { from: 'hardware', to: 'ide', kind: 'required' },
  # Языки МЭК -> Modbus
  { from: 'iec', to: 'modbus', kind: 'required' },
  # IDE -> Modbus
  { from: 'ide', to: 'modbus', kind: 'recommended' },
  # Modbus -> Промышленные протоколы
  { from: 'modbus', to: 'protocols', kind: 'required' },
  # Протоколы -> SCADA
  { from: 'protocols', to: 'scada', kind: 'recommended' },
  # Протоколы -> Продвинутый уровень
  { from: 'protocols', to: 'advanced', kind: 'required' },
  # SCADA -> Продвинутый уровень
  { from: 'scada', to: 'advanced', kind: 'recommended' }
]

skill_dependencies_data.each do |dep_data|
  from_skill = Skill.find_by(key: dep_data[:from])
  to_skill = Skill.find_by(key: dep_data[:to])

  if from_skill && to_skill
    dep = SkillDependency.find_or_create_by!(from_skill: from_skill, to_skill: to_skill) do |d|
      d.kind = dep_data[:kind]
    end
    puts "  ✅ #{from_skill.title} → #{to_skill.title} (#{dep_data[:kind]})"
  else
    missing = []
    missing << dep_data[:from] unless from_skill
    missing << dep_data[:to] unless to_skill
    puts "  ⚠️  Пропущено: не найдены навыки #{missing.join(', ')}"
  end
end

puts "  📊 Создано #{SkillDependency.count} зависимостей"

# ========================================
# 6️⃣  СОЗДАНИЕ ПРОГРЕССА ПОЛЬЗОВАТЕЛЕЙ
# ========================================
puts "\n📊 Создаем прогресс для тестирования dashboard..."

# Находим пользователей
engineer = User.find_by(email_address: 'engineer@example.com')
student = User.find_by(email_address: 'student@test.com')

if engineer
  # Инженер изучил несколько навыков
  [
    { key: 'basics', status: :completed, verified: true },
    { key: 'hardware', status: :completed, verified: true },
    { key: 'iec', status: :in_progress, verified: false },
    { key: 'ide', status: :submitted, verified: false },
    { key: 'modbus', status: :not_started, verified: false }
  ].each do |progress_data|
    skill = Skill.find_by(key: progress_data[:key])
    next unless skill

    progress = UserProgress.find_or_initialize_by(user: engineer, skill: skill)
    progress.status = progress_data[:status]

    if progress_data[:verified] && progress_data[:status] == :completed
      admin = User.find_by(email_address: 'admin@industrialprofi.com')
      progress.verified_by = admin&.id
      progress.verified_at = rand(1..30).days.ago
    end

    progress.completed_at = rand(1..60).days.ago if [ :completed, :submitted ].include?(progress_data[:status])
    progress.updated_at = rand(1..7).days.ago

    if progress.save
      puts "  ✅ #{engineer.email_address}: #{skill.title} → #{progress.status}"
    end
  end
end

if student
  # Студент только начал
  [
    { key: 'basics', status: :completed, verified: false },
    { key: 'hardware', status: :in_progress, verified: false }
  ].each do |progress_data|
    skill = Skill.find_by(key: progress_data[:key])
    next unless skill

    progress = UserProgress.find_or_initialize_by(user: student, skill: skill)
    progress.status = progress_data[:status]
    progress.completed_at = rand(1..14).days.ago if progress_data[:status] == :completed
    progress.updated_at = rand(1..3).days.ago

    if progress.save
      puts "  ✅ #{student.email_address}: #{skill.title} → #{progress.status}"
    end
  end
end

puts "\n" + "="*60
puts "🎉 БАЗА ДАННЫХ ГОТОВА К ТЕСТИРОВАНИЮ!"
puts "="*60
puts "\n📋 Для проверки личного кабинета:"
puts "-" * 60
puts "1. Войдите как engineer@example.com (пароль: password123)"
puts "2. Перейдите на /dashboard"
puts "3. Вы увидите:"
puts "   - 2 завершенных навыка"
puts "   - 1 навык на проверке"
puts "   - Активный роадмап 'Инженер АСУ ТП' с прогрессом"
puts "   - Таблицу последней активности"
puts ""
puts "Или войдите как student@test.com для просмотра начинающего пользователя"
puts "="*60
puts "�🚀 Перейдите на /plc-developer чтобы увидеть интерактивную карту!"

# ========================================
# 8️⃣  СОЗДАНИЕ КАТЕГОРИЙ НАВЫКОВ И КОМПЕТЕНЦИЙ
# ========================================
puts "\n📊 Создаем категории навыков для матрицы компетенций..."

skill_categories_data = [
  { name: 'Промышленная безопасность', slug: 'safety', icon: '🛡️', color: 'red', position: 1 },
  { name: 'Программирование ПЛК', slug: 'plc-programming', icon: '💻', color: 'blue', position: 2 },
  { name: 'SCADA системы', slug: 'scada', icon: '📊', color: 'green', position: 3 },
  { name: 'Промышленные сети', slug: 'networks', icon: '🌐', color: 'purple', position: 4 },
  { name: 'Электротехника', slug: 'electrical', icon: '⚡', color: 'amber', position: 5 }
]

created_categories = []

skill_categories_data.each do |cat_data|
  category = SkillCategory.find_or_initialize_by(slug: cat_data[:slug])

  if category.new_record?
    category.assign_attributes(cat_data)

    if category.save
      created_categories << category
      puts "  ✅ Создана категория: #{category.name}"
    else
      puts "  ❌ Ошибка создания категории #{cat_data[:name]}: #{category.errors.full_messages.join(', ')}"
    end
  else
    created_categories << category
    puts "  ⏭️  Категория уже существует: #{category.name}"
  end
end

# Привязываем существующие навыки к категориям
puts "\n🔗 Привязываем навыки к категориям..."

safety_category = SkillCategory.find_by(slug: 'safety')
plc_category = SkillCategory.find_by(slug: 'plc-programming')
scada_category = SkillCategory.find_by(slug: 'scada')
networks_category = SkillCategory.find_by(slug: 'networks')
electrical_category = SkillCategory.find_by(slug: 'electrical')

# Примеры привязки (адаптируйте под ваши навыки)
skill_category_mapping = {
  'safety-training' => safety_category,
  'electrical-safety' => safety_category,
  'ladder-logic' => plc_category,
  'structured-text' => plc_category,
  'function-blocks' => plc_category,
  'scada-basics' => scada_category,
  'hmi-design' => scada_category,
  'profinet' => networks_category,
  'ethernet-ip' => networks_category,
  'modbus' => networks_category
}

skill_category_mapping.each do |skill_key, category|
  skill = Skill.find_by(key: skill_key)
  if skill && category
    skill.update(skill_category: category)
    puts "  ✅ Навык '#{skill.title}' → #{category.name}"
  end
end

# ========================================
# 9️⃣  СОЗДАНИЕ КОМПЕТЕНЦИЙ ДЛЯ СОТРУДНИКОВ
# ========================================
puts "\n🎯 Создаем компетенции для сотрудников..."

# Получаем организацию и её сотрудников
prom_org = Organization.find_by(name: 'ООО "ПромАвтоматика"')

if prom_org
  # Получаем навыки для компетенций
  safety_skills = Skill.where(skill_category: safety_category).limit(3)
  plc_skills = Skill.where(skill_category: plc_category).limit(5)

  # Инженер с высокими компетенциями
  engineer = User.find_by(email_address: 'engineer@example.com')

  if engineer
    puts "\n  👨‍💻 Создаем компетенции для #{engineer.email_address}..."

    # Высокий уровень по ПЛК
    plc_skills.each_with_index do |skill, index|
      progress = UserProgress.find_or_initialize_by(user: engineer, skill: skill)
      progress.assign_attributes(
        status: :completed,
        competency_level: [ 3, 4, 5, 4, 3 ][index], # Разные уровни
        certificate_expiry_date: (index.even? ? 1.year.from_now : 2.years.from_now),
        certificate_number: "CERT-#{rand(10000..99999)}",
        required_for_position: index < 2, # Первые 2 обязательны
        completed_at: rand(1..6).months.ago,
        verified_at: rand(1..6).months.ago,
        verified_by: User.find_by(email_address: 'admin@industrialprofi.com')&.id
      )

      if progress.save
        puts "    ✅ #{skill.title}: уровень #{progress.competency_level} (#{progress.competency_badge[:label]})"
      end
    end

    # Средний уровень по безопасности
    safety_skills.each_with_index do |skill, index|
      progress = UserProgress.find_or_initialize_by(user: engineer, skill: skill)
      progress.assign_attributes(
        status: :completed,
        competency_level: [ 2, 3, 2 ][index],
        certificate_expiry_date: 6.months.from_now, # Скоро истекает!
        certificate_number: "SAFETY-#{rand(10000..99999)}",
        required_for_position: true,
        completed_at: 8.months.ago,
        verified_at: 8.months.ago,
        verified_by: User.find_by(email_address: 'admin@industrialprofi.com')&.id
      )

      if progress.save
        puts "    ✅ #{skill.title}: уровень #{progress.competency_level} (истекает через 6 мес)"
      end
    end
  end

  # Менеджер с базовыми компетенциями
  manager = User.find_by(email_address: 'manager@factory.com')

  if manager
    puts "\n  👔 Создаем компетенции для #{manager.email_address}..."

    # Только обязательные навыки безопасности
    safety_skills.first(2).each do |skill|
      progress = UserProgress.find_or_initialize_by(user: manager, skill: skill)
      progress.assign_attributes(
        status: :completed,
        competency_level: 1, # Начальный уровень
        certificate_expiry_date: 3.months.ago, # ИСТЕК!
        certificate_number: "MGR-#{rand(10000..99999)}",
        required_for_position: true,
        completed_at: 1.year.ago,
        verified_at: 1.year.ago,
        verified_by: User.find_by(email_address: 'admin@industrialprofi.com')&.id
      )

      if progress.save
        puts "    ⚠️  #{skill.title}: уровень #{progress.competency_level} (СЕРТИФИКАТ ИСТЕК!)"
      end
    end
  end

  # Студент - в процессе обучения
  student = User.find_by(email_address: 'student@test.com')

  if student && prom_org.users.include?(student)
    puts "\n  🎓 Создаем компетенции для #{student.email_address}..."

    plc_skills.first(3).each_with_index do |skill, index|
      progress = UserProgress.find_or_initialize_by(user: student, skill: skill)
      progress.assign_attributes(
        status: [ :in_progress, :submitted, :in_progress ][index],
        competency_level: [ 1, 2, 1 ][index],
        completed_at: index == 1 ? 1.week.ago : nil,
        notes: "В процессе изучения"
      )

      if progress.save
        puts "    📚 #{skill.title}: #{progress.status} (уровень #{progress.competency_level})"
      end
    end
  end
end

# ========================================
# 🔟 СОЗДАНИЕ ТРЕБОВАНИЙ К ДОЛЖНОСТЯМ
# ========================================
puts "\n📋 Создаем требования к должностям..."

if prom_org
  position_requirements_data = [
    # Инженер АСУ ТП
    { position: 'Инженер АСУ ТП', skill_key: 'ladder-logic', level: 4, mandatory: true },
    { position: 'Инженер АСУ ТП', skill_key: 'structured-text', level: 3, mandatory: true },
    { position: 'Инженер АСУ ТП', skill_key: 'safety-training', level: 2, mandatory: true },
    { position: 'Инженер АСУ ТП', skill_key: 'profinet', level: 3, mandatory: false },

    # Менеджер проектов
    { position: 'Менеджер проектов', skill_key: 'safety-training', level: 1, mandatory: true },
    { position: 'Менеджер проектов', skill_key: 'scada-basics', level: 2, mandatory: false }
  ]

  position_requirements_data.each do |req_data|
    skill = Skill.find_by(key: req_data[:skill_key])

    if skill
      requirement = PositionRequirement.find_or_initialize_by(
        organization: prom_org,
        skill: skill
      )

      requirement.assign_attributes(
        position_name: req_data[:position],
        required_level: req_data[:level],
        mandatory: req_data[:mandatory]
      )

      if requirement.save
        mandatory_text = req_data[:mandatory] ? '(обязательно)' : '(желательно)'
        puts "  ✅ #{req_data[:position]}: #{skill.title} - уровень #{req_data[:level]} #{mandatory_text}"
      end
    end
  end
end

puts "\n" + "="*60
puts "✅ SEED ДАННЫЕ ДЛЯ КОМПЕТЕНЦИЙ УСПЕШНО СОЗДАНЫ!"
puts "="*60

puts "\n📊 Статистика компетенций:"
puts "  • Категорий навыков: #{SkillCategory.count}"
puts "  • Компетенций создано: #{UserProgress.with_competency.count}"
puts "  • Экспертов (уровень 4-5): #{UserProgress.experts.count}"
puts "  • Истекающих сертификатов: #{UserProgress.expiring_soon.count}"
puts "  • Истекших сертификатов: #{UserProgress.expired.count}"
puts "  • Требований к должностям: #{PositionRequirement.count}"

puts "\n🔗 Доступ к матрице компетенций:"
puts "  URL: /competency_matrix"
puts "  Войдите как: admin@industrialprofi.com (password123)"
puts "\n"
