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
puts "\n�️  Создаем роадмапы и топики..."

# Создаем роадмап для PLC Developer
plc_roadmap = Roadmap.find_or_create_by!(slug: 'plc-developer') do |r|
  r.title = 'Инженер АСУ ТП'
  r.description = 'Дорожная карта для программиста промышленных контроллеров'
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

# Привязываем навыки к топикам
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
    skill.update(topic: topic)
    puts "  🔗 Навык '#{skill.title}' → Топик '#{topic.title}'"
  end
end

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
    
    progress.completed_at = rand(1..60).days.ago if [:completed, :submitted].include?(progress_data[:status])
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

