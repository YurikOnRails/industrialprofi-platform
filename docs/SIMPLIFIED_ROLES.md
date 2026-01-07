# 🔄 Упрощенная схема ролей

## ✅ Что изменилось:

### Старая схема (сложная):
```ruby
enum :role, { owner: 0, admin: 1, employee: 2 }
```
- **owner** — владелец организации
- **admin** — администратор/менеджер  
- **employee** — обычный сотрудник

**Проблемы:**
- Сложно для понимания
- Менеджер, уволившись, терял аккаунт
- Студент не мог "превратиться" в корпоративного пользователя

---

### Новая схема (простая):
```ruby
enum :role, { admin: 0, member: 1 }
```
- **admin** — Владелец/Менеджер (платит, управляет, приглашает, видит матрицу прогресса)
- **member** — Инженер (учится, отмечает прогресс)

**Преимущества:**
✅ Менеджер может уволиться и стать инженером в другой компании (просто меняется роль)
✅ Студент может получить инвайт в организацию и "превратиться" в корпоративного пользователя
✅ Один аккаунт на всю жизнь — меняются только организации и роли

---

## 🎯 Типы пользователей:

### 1. **Свободный агент (Free Agent)** 
- Студент или самоучка
- НЕ привязан к организации
- Учится бесплатно или на личном тарифе
- Отмечает свой прогресс

**Пример:** `student@test.com`

```ruby
user.free_agent? # => true
user.memberships.none? # => true
```

---

### 2. **Член организации (Member)**
- Инженер в компании
- Привязан к одной или нескольким организациям с ролью `:member`
- Компания платит за доступ
- Менеджер видит его прогресс

**Пример:** `engineer@example.com`

```ruby
user.member_of?(organization) # => true
user.member_organizations # => [#<Organization...>]
```

---

### 3. **Администратор организации (Admin)**
- Владелец/Менеджер компании
- Роль `:admin` в организации
- Платит за подписку
- Приглашает сотрудников
- Видит матрицу прогресса команды

**Пример:** `admin@industrialprofi.com`, `manager@factory.com`

```ruby
user.admin_of?(organization) # => true
user.admin_anywhere? # => true  # админ хотя бы в одной организации
user.admin_organizations # => [#<Organization...>]
```

---

## 🔄 Сценарии перехода:

### Сценарий 1: Студент → Инженер в компании
```ruby
# Студент учится самостоятельно
student = User.find_by(email: 'student@test.com')
student.free_agent? # => true

# Компания приглашает его
organization = Organization.find_by(name: 'ООО "ПромАвтоматика"')
Membership.create!(user: student, organization: organization, role: :member)

# Теперь он инженер в компании
student.free_agent? # => false
student.member_of?(organization) # => true
```

---

### Сценарий 2: Менеджер увольняется и идет инженером в другую компанию
```ruby
# Менеджер в компании A
manager = User.find_by(email: 'manager@factory.com')
company_a = Organization.find_by(name: 'АО "ЗаводЭнерго"')

manager.admin_of?(company_a) # => true

# Увольняется из компании A
Membership.find_by(user: manager, organization: company_a).destroy

# Устраивается инженером в компанию B
company_b = Organization.find_by(name: 'ООО "ПромАвтоматика"')
Membership.create!(user: manager, organization: company_b, role: :member)

# Тот же аккаунт, другая роль
manager.admin_of?(company_a) # => false
manager.member_of?(company_b) # => true
```

---

### Сценарий 3: Инженер растет до менеджера
```ruby
engineer = User.find_by(email: 'engineer@example.com')
company = Organization.find_by(name: 'ООО "ПромАвтоматика"')

# Был member
membership = Membership.find_by(user: engineer, organization: company)
membership.role # => "member"

# Повышение до admin
membership.update!(role: :admin)

# Теперь admin
engineer.admin_of?(company) # => true
```

---

## 🛠️ Helper методы в модели User:

```ruby
# Проверка статуса
user.free_agent?              # Свободный агент (без организации)
user.admin_anywhere?          # Админ хотя бы в одной организации
user.admin_of?(organization)  # Админ в конкретной организации
user.member_of?(organization) # Член в конкретной организации

# Получение организаций
user.admin_organizations      # Все организации, где admin
user.member_organizations     # Все организации, где member
user.organizations            # Все организации (любая роль)
```

---

## 📊 Новые тестовые данные:

| Email | Пароль | Статус | Организации |
|-------|--------|--------|-------------|
| **student@test.com** | password123 | Свободный агент | Нет |
| **engineer@example.com** | password123 | Member | ООО "ПромАвтоматика" |
| **admin@industrialprofi.com** | password123 | Admin + Member | ООО "ПромАвтоматика" (admin), АО "ЗаводЭнерго" (member) |
| **manager@factory.com** | password123 | Admin | АО "ЗаводЭнерго" |
| **freelancer@example.com** | password123 | Admin | ИП Иванов (Фриланс) |

---

## 🚀 Миграция:

Миграция автоматически преобразует старые роли:

```sql
-- owner (0) и admin (1) → admin (0)
-UPDATE memberships SET role = 0 WHERE role IN (0, 1)

-- employee (2) → member (1)
UPDATE memberships SET role = 1 WHERE role = 2
```

---

## 📝 Changelog:

### Измененные файлы:
1. ✅ `app/models/membership.rb` — новый enum
2. ✅ `app/models/user.rb` — добавлены helper методы
3. ✅ `db/migrate/...simplify_membership_roles.rb` — миграция
4. ✅ `db/seeds.rb` — обновлены тестовые данные

---

## ⚠️ Breaking Changes:

Если в коде использовались старые роли, нужно заменить:

```ruby
# СТАРОЕ → НОВОЕ
membership.owner?    → membership.admin?
membership.employee? → membership.member?
```

---

## 🎉 Итог:

Теперь система ролей:
- ✅ Простая и понятная
- ✅ Гибкая (пользователь может менять организации)
- ✅ Долгосрочная (один аккаунт на всю карьеру)
- ✅ SaaS-friendly (легко масштабируется)

**Документация обновлена:** 2026-01-08
