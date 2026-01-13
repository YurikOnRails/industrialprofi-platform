# 🚀 Деплой и On-Premise развёртывание

> Этот документ описывает архитектуру развёртывания IndustrialPROFI для SaaS и On-Premise клиентов.

---

## 1. Архитектура для self-hosted

```
┌─────────────────────────────────────────────────────────┐
│                   Docker Container                       │
│  ┌─────────────────────────────────────────────────┐    │
│  │            Rails 8 Application                   │    │
│  │  ┌─────────┐  ┌─────────┐  ┌─────────────────┐  │    │
│  │  │ Puma    │  │ Solid   │  │ SQLite Database │  │    │
│  │  │ (Web)   │  │ Queue   │  │ (Single File)   │  │    │
│  │  └─────────┘  └─────────┘  └─────────────────┘  │    │
│  └─────────────────────────────────────────────────┘    │
│                                                         │
│  Volume: /data/production.sqlite3                       │
│  Volume: /data/storage/ (для будущих файлов)            │
└─────────────────────────────────────────────────────────┘
```

---

## 2. Почему это просто

| Компонент | Преимущество |
|-----------|--------------|
| **SQLite** | Вся БД в одном файле, легко бэкапить и мигрировать |
| **Kamal** | Деплой одной командой `kamal deploy` |
| **Docker** | Изолированное окружение, работает везде |
| **Нет Redis/PostgreSQL** | Меньше зависимостей = меньше точек отказа |

---

## 3. Технический стек

- **Rails 8** + Hotwire (Turbo + Stimulus)
- **SQLite** — простота + on-premise готовность
- **Cytoscape.js** + dagre — визуализация графов
- **Kamal** — деплой
- **Solid Queue** — фоновые задачи (вместо Sidekiq/Redis)
- **ActionMailer** — email-уведомления

---

## 4. Команды для клиента (On-Premise)

```bash
# Установка на сервер клиента
docker pull industrialprofi/app:latest

# Запуск
docker run -d \
  --name industrialprofi \
  -v /opt/industrialprofi/data:/rails/storage \
  -p 3000:3000 \
  -e RAILS_MASTER_KEY=xxx \
  -e SECRET_KEY_BASE=yyy \
  industrialprofi/app:latest

# Бэкап БД
docker exec industrialprofi cp /rails/storage/production.sqlite3 /backup/

# Восстановление из бэкапа
docker stop industrialprofi
cp /backup/production.sqlite3 /opt/industrialprofi/data/
docker start industrialprofi

# Обновление
docker pull industrialprofi/app:latest
docker stop industrialprofi
docker rm industrialprofi
# Повторить команду запуска
```

---

## 5. Настройка Kamal

```yaml
# config/deploy.yml
service: industrialprofi
image: industrialprofi/app

servers:
  web:
    - 192.168.1.100 # IP сервера

registry:
  username: industrialprofi
  password:
    - KAMAL_REGISTRY_PASSWORD

env:
  clear:
    RAILS_ENV: production
  secret:
    - RAILS_MASTER_KEY
    - SECRET_KEY_BASE

volumes:
  - "/opt/industrialprofi/data:/rails/storage"

healthcheck:
  path: /up
  port: 3000
```

---

## 6. Модель продажи

| Опция | Описание | Цена |
|-------|----------|------|
| **SaaS Starter** | До 10 сотрудников, базовый функционал | 2 900₽/мес |
| **SaaS Pro** | До 50 сотрудников, полный функционал | 9 900₽/мес |
| **SaaS Enterprise** | Безлимит, приоритетная поддержка | 29 900₽/мес |
| **On-Premise** | Установка на сервер клиента | 150 000₽ + 30 000₽/год поддержка |

### Почему On-Premise дороже?

1. **Безопасность данных** — данные не покидают контур компании
2. **Требования регуляторов** — КИИ, персональные данные
3. **Кастомизация** — можно дорабатывать под клиента
4. **Нет абонентки** — единоразовая оплата (психологически проще для бухгалтерии)

---

## 7. Чеклист перед деплоем в продакшен

### Безопасность

- [ ] Настроен HTTPS (Let's Encrypt или CloudFlare)
- [ ] RAILS_MASTER_KEY в переменных окружения
- [ ] Сильный пароль для admin-аккаунта
- [ ] Brakeman не показывает критических уязвимостей
- [ ] CORS настроен корректно

### Производительность

- [ ] Assets прекомпилированы (`rails assets:precompile`)
- [ ] Настроен кэш для статики (Nginx/CloudFlare)
- [ ] Мониторинг включён (опционально: AppSignal, Sentry)

### База данных

- [ ] Автоматические бэкапы настроены (cron)
- [ ] Тестовое восстановление из бэкапа успешно
- [ ] Миграции выполнены (`rails db:migrate`)

### Email

- [ ] SMTP настроен (Postmark, Mailgun, или встроенный)
- [ ] Тестовое письмо отправлено и получено

---

## 8. Мониторинг (опционально для MVP)

### Базовый мониторинг

```ruby
# config/routes.rb
get "/up", to: -> (env) { [200, {}, ["OK"]] }
```

### Расширенный (после MVP)

- **AppSignal** — мониторинг ошибок и производительности
- **Sentry** — трекинг ошибок
- **UptimeRobot** — мониторинг доступности (бесплатно)

---

## 9. Резервное копирование

### Автоматический бэкап (cron)

```bash
# /etc/cron.daily/industrialprofi-backup
#!/bin/bash
DATE=$(date +%Y%m%d)
docker exec industrialprofi sqlite3 /rails/storage/production.sqlite3 ".backup '/rails/storage/backup-$DATE.sqlite3'"
# Опционально: загрузка в S3/Яндекс.Облако
```

### Ротация бэкапов

```bash
# Хранить последние 7 дней
find /opt/industrialprofi/data/ -name "backup-*.sqlite3" -mtime +7 -delete
```
