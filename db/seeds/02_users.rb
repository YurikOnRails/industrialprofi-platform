# frozen_string_literal: true

# 02_users.rb
# Создание тестовых пользователей с FFaker и их членств в организациях

require "ffaker"

puts "  👤 Создание пользователей..."

# Находим организации
prom_org = Organization.find_by(name: 'ООО "ПромАвтоматика"')
factory_org = Organization.find_by(name: 'АО "ЗаводЭнерго"')
sibmash_org = Organization.find_by(name: 'ООО "СибМаш"')
neftegaz_org = Organization.find_by(name: 'АО "НефтеГазПереработка"')
ural_org = Organization.find_by(name: 'ООО "УралЭлектроМонтаж"')

# Таблица транслитерации
TRANSLIT = {
  "а" => "a", "б" => "b", "в" => "v", "г" => "g", "д" => "d", "е" => "e",
  "ё" => "e", "ж" => "zh", "з" => "z", "и" => "i", "й" => "y", "к" => "k",
  "л" => "l", "м" => "m", "н" => "n", "о" => "o", "п" => "p", "р" => "r",
  "с" => "s", "т" => "t", "у" => "u", "ф" => "f", "х" => "h", "ц" => "ts",
  "ч" => "ch", "ш" => "sh", "щ" => "sch", "ъ" => "", "ы" => "y", "ь" => "",
  "э" => "e", "ю" => "yu", "я" => "ya"
}.freeze

def transliterate(text)
  text.downcase.chars.map { |c| TRANSLIT[c] || c }.join
end

# Русские имена и фамилии для генерации
MALE_NAMES = [
  { ru: "Александр", en: "aleksandr" },
  { ru: "Дмитрий", en: "dmitry" },
  { ru: "Максим", en: "maksim" },
  { ru: "Сергей", en: "sergey" },
  { ru: "Андрей", en: "andrey" },
  { ru: "Алексей", en: "alexey" },
  { ru: "Артём", en: "artem" },
  { ru: "Илья", en: "ilya" },
  { ru: "Кирилл", en: "kirill" },
  { ru: "Михаил", en: "mikhail" },
  { ru: "Никита", en: "nikita" },
  { ru: "Егор", en: "egor" },
  { ru: "Иван", en: "ivan" },
  { ru: "Владимир", en: "vladimir" },
  { ru: "Николай", en: "nikolay" },
  { ru: "Павел", en: "pavel" },
  { ru: "Роман", en: "roman" },
  { ru: "Евгений", en: "evgeny" },
  { ru: "Денис", en: "denis" },
  { ru: "Олег", en: "oleg" },
  { ru: "Виктор", en: "viktor" }
].freeze

FEMALE_NAMES = [
  { ru: "Анна", en: "anna" },
  { ru: "Мария", en: "maria" },
  { ru: "Елена", en: "elena" },
  { ru: "Наталья", en: "natalia" },
  { ru: "Ольга", en: "olga" },
  { ru: "Татьяна", en: "tatiana" },
  { ru: "Екатерина", en: "ekaterina" },
  { ru: "Светлана", en: "svetlana" },
  { ru: "Ирина", en: "irina" },
  { ru: "Юлия", en: "yulia" },
  { ru: "Дарья", en: "daria" },
  { ru: "Алина", en: "alina" }
].freeze

LAST_NAMES = [
  { ru: "Иванов", en: "ivanov" },
  { ru: "Петров", en: "petrov" },
  { ru: "Сидоров", en: "sidorov" },
  { ru: "Козлов", en: "kozlov" },
  { ru: "Новиков", en: "novikov" },
  { ru: "Морозов", en: "morozov" },
  { ru: "Волков", en: "volkov" },
  { ru: "Соловьёв", en: "solovyov" },
  { ru: "Васильев", en: "vasiliev" },
  { ru: "Зайцев", en: "zaytsev" },
  { ru: "Павлов", en: "pavlov" },
  { ru: "Семёнов", en: "semenov" },
  { ru: "Голубев", en: "golubev" },
  { ru: "Виноградов", en: "vinogradov" },
  { ru: "Богданов", en: "bogdanov" },
  { ru: "Фёдоров", en: "fedorov" },
  { ru: "Михайлов", en: "mikhailov" },
  { ru: "Беляев", en: "belyaev" },
  { ru: "Тарасов", en: "tarasov" },
  { ru: "Белов", en: "belov" },
  { ru: "Комаров", en: "komarov" },
  { ru: "Орлов", en: "orlov" },
  { ru: "Киселёв", en: "kiselev" },
  { ru: "Макаров", en: "makarov" },
  { ru: "Андреев", en: "andreev" },
  { ru: "Ковалёв", en: "kovalev" },
  { ru: "Ильин", en: "ilyin" },
  { ru: "Гусев", en: "gusev" },
  { ru: "Титов", en: "titov" }
].freeze

# Генератор имени
def generate_russian_name(gender = :male)
  first_names = gender == :male ? MALE_NAMES : FEMALE_NAMES
  name = first_names.sample
  surname = LAST_NAMES.sample
  
  # Для женских фамилий добавляем окончание "а"
  surname_ru = surname[:ru]
  surname_en = surname[:en]
  if gender == :female && surname[:ru].end_with?("ов", "ев", "ёв", "ин")
    surname_ru = surname[:ru] + "а"
    surname_en = surname[:en] + "a"
  end
  
  { 
    first_name: name[:ru], 
    last_name: surname_ru,
    email_prefix: "#{name[:en]}.#{surname_en}"
  }
end

# Хелпер для создания пользователя
def create_user(email:, password:, first_name:, last_name:, memberships:, description:)
  user = User.find_or_initialize_by(email_address: email)

  if user.new_record?
    user.password = password
    user.password_confirmation = password
    user.first_name = first_name
    user.last_name = last_name

    if user.save
      puts "     ✅ #{user.full_name} (#{email}) — #{description}"

      # Создаём членства
      memberships&.each do |membership_data|
        next unless membership_data[:organization]

        Membership.find_or_create_by!(
          user: user,
          organization: membership_data[:organization]
        ) do |m|
          m.role = membership_data[:role]
        end
      end
      
      user
    else
      puts "     ❌ #{email}: #{user.errors.full_messages.join(', ')}"
      nil
    end
  else
    puts "     ⏭️  #{user.full_name} — уже существует"
    user
  end
end

# ========================================
# СИСТЕМНЫЕ ПОЛЬЗОВАТЕЛИ (фиксированные)
# ========================================

puts "\n  👑 Системные пользователи:"

# Суперадмин платформы
create_user(
  email: "admin@industrialprofi.com",
  password: "password",
  first_name: "Администратор",
  last_name: "Системы",
  description: "Суперадмин платформы",
  memberships: [
    { organization: prom_org, role: :admin },
    { organization: factory_org, role: :admin }
  ]
)

# Демо-руководитель
create_user(
  email: "manager@demo.ru",
  password: "password",
  first_name: "Владимир",
  last_name: "Руководителев",
  description: "Руководитель отдела АСУ ТП",
  memberships: [
    { organization: prom_org, role: :admin }
  ]
)

# Демо-инженер
create_user(
  email: "engineer@demo.ru",
  password: "password",
  first_name: "Алексей",
  last_name: "Инженеров",
  description: "Инженер АСУ ТП",
  memberships: [
    { organization: prom_org, role: :member }
  ]
)

# ========================================
# ПромАвтоматика — команда АСУ ТП (5 человек)
# ========================================

puts "\n  🏭 ООО \"ПромАвтоматика\":"

prom_team = [
  { role: :member, job: "Инженер АСУ ТП" },
  { role: :member, job: "Инженер АСУ ТП" },
  { role: :member, job: "Техник КИПиА" },
  { role: :member, job: "Электрик" },
  { role: :admin, job: "Главный инженер" }
]

prom_team.each_with_index do |member, idx|
  name = generate_russian_name(idx.even? ? :male : :female)
  create_user(
    email: "#{name[:email_prefix]}@promavtomatika.ru",
    password: "password",
    first_name: name[:first_name],
    last_name: name[:last_name],
    description: member[:job],
    memberships: [
      { organization: prom_org, role: member[:role] }
    ]
  )
end

# ========================================
# ЗаводЭнерго — электрики и сварщики (6 человек)
# ========================================

puts "\n  ⚡ АО \"ЗаводЭнерго\":"

factory_team = [
  { role: :admin, job: "Главный энергетик" },
  { role: :member, job: "Электрик III группы" },
  { role: :member, job: "Электрик IV группы" },
  { role: :member, job: "Электрик V группы" },
  { role: :member, job: "Сварщик НАКС" },
  { role: :member, job: "Специалист ОТ" }
]

factory_team.each_with_index do |member, idx|
  name = generate_russian_name(idx == 1 ? :female : :male)
  create_user(
    email: "#{name[:email_prefix]}@zavodenergo.ru",
    password: "password",
    first_name: name[:first_name],
    last_name: name[:last_name],
    description: member[:job],
    memberships: [
      { organization: factory_org, role: member[:role] }
    ]
  )
end

# ========================================
# СибМаш — небольшая команда (3 человека)
# ========================================

puts "\n  🔧 ООО \"СибМаш\":"

sibmash_team = [
  { role: :admin, job: "Директор" },
  { role: :member, job: "Сварщик" },
  { role: :member, job: "Электрик" }
]

sibmash_team.each_with_index do |member, idx|
  name = generate_russian_name(:male)
  create_user(
    email: "#{name[:email_prefix]}@sibmash.ru",
    password: "password",
    first_name: name[:first_name],
    last_name: name[:last_name],
    description: member[:job],
    memberships: [
      { organization: sibmash_org, role: member[:role] }
    ]
  )
end

# ========================================
# НефтеГазПереработка — большая команда (8 человек)
# ========================================

puts "\n  🛢️ АО \"НефтеГазПереработка\":"

neftegaz_team = [
  { role: :admin, job: "Начальник службы АСУ ТП" },
  { role: :admin, job: "Главный технолог" },
  { role: :member, job: "Инженер АСУ ТП" },
  { role: :member, job: "Инженер АСУ ТП" },
  { role: :member, job: "Инженер КИПиА" },
  { role: :member, job: "Сварщик НАКС (трубопроводы)" },
  { role: :member, job: "Специалист ОТ" },
  { role: :member, job: "Электрик" }
]

neftegaz_team.each_with_index do |member, idx|
  name = generate_russian_name(idx % 3 == 0 ? :female : :male)
  create_user(
    email: "#{name[:email_prefix]}@neftegaz.ru",
    password: "password",
    first_name: name[:first_name],
    last_name: name[:last_name],
    description: member[:job],
    memberships: [
      { organization: neftegaz_org, role: member[:role] }
    ]
  )
end

# ========================================
# УралЭлектроМонтаж — электрики (4 человека)
# ========================================

puts "\n  🔌 ООО \"УралЭлектроМонтаж\":"

ural_team = [
  { role: :admin, job: "Мастер участка" },
  { role: :member, job: "Электромонтёр" },
  { role: :member, job: "Электромонтёр" },
  { role: :member, job: "Специалист ОТ" }
]

ural_team.each_with_index do |member, idx|
  name = generate_russian_name(idx == 3 ? :female : :male)
  create_user(
    email: "#{name[:email_prefix]}@uralelectro.ru",
    password: "password",
    first_name: name[:first_name],
    last_name: name[:last_name],
    description: member[:job],
    memberships: [
      { organization: ural_org, role: member[:role] }
    ]
  )
end

puts "\n  📊 Итого пользователей: #{User.count}"
