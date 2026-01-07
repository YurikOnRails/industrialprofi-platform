# 📝 Изменения в Roadmap функционале

## Что было исправлено:

### 1. ✅ Исправлена проблема с глючащими надписями в SVG

**Проблема:** При наведении курсора на текстовые элементы в SVG карте, они "прыгали" и меняли координаты.

**Решение:** 
- Добавлено свойство `pointer-events: none` ко всем текстовым элементам SVG
- Добавлено глобальное правило `svg text { pointer-events: none !important; }` для всех text элементов

**Файл:** `app/views/roadmaps/index.html.erb`

```css
/* ВАЖНО: Все текстовые элементы НЕ должны перехватывать события мыши */
.title-text { 
  pointer-events: none;  /* Предотвращает глюки при наведении */
}
.node-text { 
  pointer-events: none;  /* Предотвращает глюки при наведении */
}
.sub-text { 
  pointer-events: none;  /* Предотвращает глюки при наведении */
}

/* Дополнительно: все text элементы в SVG игнорируют события мыши */
svg text {
  pointer-events: none !important;  /* Принудительно отключаем для всех text */
}
```

---

### 2. ✅ Переименованы роуты с `roadmap` на `plc-developer`

**Старые URL:**
- `/roadmap` → Главная страница карты
- `/roadmap/skills/:key` → Детали навыка

**Новые URL:**
- `/plc-developer` → Главная страница карты программиста ПЛК
- `/plc-developer/skills/:key` → Детали навыка

**Что изменилось:**

| Файл | Изменение |
|------|-----------|
| `config/routes.rb` | Роуты переименованы на `plc_developer` |
| `app/controllers/roadmaps_controller.rb` | Обновлены комментарии с новым URL |
| `app/javascript/controllers/roadmap_controller.js` | URL для загрузки навыков: `/plc-developer/skills/` |
| `app/views/**/*.erb` | Все ссылки `roadmap_path` → `plc_developer_path` |
| `db/seeds.rb` | Финальное сообщение обновлено на новый URL |

**Команда для обновления ссылок:**
```bash
find app/views -name "*.erb" -type f -exec sed -i 's/roadmap_path/plc_developer_path/g' {} +
```

---

### 3. ✅ Добавлены тестовые пользователи и организации в seeds.rb

**Что добавлено:**

#### 👤 Пользователи (5 штук):

| Email | Пароль | Роль |
|-------|--------|------|
| admin@industrialprofi.com | password123 | Супер-админ (Owner + Admin) |
| manager@example.com | password123 | Менеджер (Admin) |
| engineer@example.com | password123 | Инженер (Employee) |
| owner@factory.com | password123 | Владелец завода (Owner) |
| student@test.com | password123 | Студент (без организации) |

#### 🏢 Организации (3 штуки):

| Название | ИНН | Тариф (Tier) | Оплачено до |
|----------|-----|--------------|-------------|
| ООО "ПромАвтоматика" | 7701234567 | 2 (Pro) | +1 год |
| АО "ЗаводЭнерго" | 7702345678 | 3 (Enterprise) | +1 год |
| ИП Иванов (Фриланс) | 503456789012 | 1 (Basic) | +1 год |

#### 🔗 Членства (Memberships):

- **admin@industrialprofi.com**:
  - Owner в "ООО ПромАвтоматика"
  - Admin в "АО ЗаводЭнерго"
  
- **manager@example.com**:
  - Admin в "ООО ПромАвтоматика"
  
- **engineer@example.com**:
  - Employee в "ООО ПромАвтоматика"
  
- **owner@factory.com**:
  - Owner в "АО ЗаводЭнерго"

---

## 🚀 Как использовать:

### Запуск seeds:
```bash
rails db:seed
```

### Вход в систему:
1. Перейдите на http://localhost:3000
2. Нажмите "Войти"
3. Используйте любой из email/пароль выше (например, `admin@industrialprofi.com` / `password123`)

### Просмотр дорожной карты:
- Перейдите на http://localhost:3000/plc-developer
- Или используйте dropdown меню "Дорожные карты" → "Программист ПЛК"

---

## 📊 Статистика после seeds:

```
Всего пользователей: 5
Всего организаций: 3
Всего членств: 5
Всего навыков: 7
```

---

## 🔧 Технические детали:

### Роли в системе (enum):
```ruby
enum :role, { owner: 0, admin: 1, employee: 2 }
```

- **owner** (0) — полный доступ к организации
- **admin** (1) — административный доступ
- **employee** (2) — обычный сотрудник

### Аутентификация:
- Используется `has_secure_password` (bcrypt)
- Пароли хэшируются автоматически
- Все тестовые пароли: `password123`

---

## 📝 Файлы, затронутые изменениями:

1. `config/routes.rb` — новые роуты
2. `app/controllers/roadmaps_controller.rb` — обновлены комментарии
3. `app/javascript/controllers/roadmap_controller.js` — новый URL
4. `app/views/roadmaps/index.html.erb` — исправлен SVG
5. `app/views/**/*.erb` — обновлены все ссылки
6. `db/seeds.rb` — добавлены пользователи и организации

---

## ⚠️ Важно:

- Все созданные пользователи имеют один и тот же пароль: **password123**
- Это **ТЕСТОВЫЕ** данные для разработки
- В продакшене используйте безопасные пароли!
- Студент (`student@test.com`) не привязан ни к какой организации

---

## 🎯 Следующие шаги:

1. ✅ Войдите под разными учетными записями и проверьте доступы
2. ✅ Протестируйте roadmap на `/plc-developer`
3. ✅ Проверьте админку на `/admin/skill_nodes`
4. ✅ Убедитесь, что текст в SVG больше не глючит

---

Все работает! 🚀
