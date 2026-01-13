# frozen_string_literal: true

# 02_users.rb
# Создание тестовых пользователей и их членств в организациях

puts "  👤 Создание пользователей..."

# Находим организации
prom_org = Organization.find_by(name: 'ООО "ПромАвтоматика"')
factory_org = Organization.find_by(name: 'АО "ЗаводЭнерго"')

# Тестовые пользователи
users_data = [
  {
    email_address: "admin@industrialprofi.com",
    password: "password",
    description: "Суперадмин платформы",
    memberships: [
      { organization: prom_org, role: :admin },
      { organization: factory_org, role: :admin }
    ]
  },
  {
    email_address: "manager@demo.ru",
    password: "password",
    description: "Руководитель отдела АСУ ТП",
    memberships: [
      { organization: prom_org, role: :admin }
    ]
  },
  {
    email_address: "engineer@demo.ru",
    password: "password",
    description: "Инженер АСУ ТП",
    memberships: [
      { organization: prom_org, role: :member }
    ]
  }
]

users_data.each do |user_data|
  user = User.find_or_initialize_by(email_address: user_data[:email_address])

  if user.new_record?
    user.password = user_data[:password]
    user.password_confirmation = user_data[:password]

    if user.save
      puts "     ✅ #{user.email_address} — #{user_data[:description]}"

      # Создаём членства
      user_data[:memberships]&.each do |membership_data|
        next unless membership_data[:organization]

        Membership.find_or_create_by!(
          user: user,
          organization: membership_data[:organization]
        ) do |m|
          m.role = membership_data[:role]
        end
      end
    else
      puts "     ❌ #{user_data[:email_address]}: #{user.errors.full_messages.join(', ')}"
    end
  else
    puts "     ⏭️  #{user.email_address} — уже существует"
  end
end
