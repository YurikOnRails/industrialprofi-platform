# 📝 План реализации: Skills Matrix & Learning Platform

## Обзор

Реализация системы управления компетенциями с 3 типами пользователей и матрицей навыков.

**Документы:**
- Спецификация UI/UX: `docs/UI_UX_SPECIFICATION.md`
- Упрощенная схема ролей: `docs/SIMPLIFIED_ROLES.md`

---

## ✅ Phase 1: Базовая система навыков (MVP)

### 1.1. Создать модель Skill
```bash
rails g model Skill key:string title:string description:text category:string position:integer
rails db:migrate
```

**Поля:**
- `key` (string) — уникальный ключ (например `modbus-rtu`)
- `title` (string) — название навыка
- `description` (text) — описание (используем ActionText для rich content)
- `category` (string) — категория (основы, протоколы, IDE,extended)
- `position` (integer) — порядок отображения

**Модель:**
```ruby
class Skill < ApplicationRecord
  has_rich_text :description
  has_many :user_skills, dependent: :destroy
  has_many :users, through: :user_skills
  
  validates :key, presence: true, uniqueness: true
  validates :title, presence: true
  
  scope :ordered, -> { order(:position, :title) }
  scope :by_category, ->(cat) { where(category: cat) }
end
```

---

### 1.2. Создать модель UserSkill (Progress Tracking)
```bash
rails g model UserSkill user:references skill:references status:integer completed_at:datetime verified_by:references verified_at:datetime notes:text
rails db:migrate
```

**Модель:**
```ruby
class UserSkill < ApplicationRecord
  belongs_to :user
  belongs_to :skill
  belongs_to :verified_by, class_name: 'User', optional: true
  
  enum :status, { 
    not_started: 0,    # Еще не начат
    in_progress: 1,    # В процессе изучения
    self_completed: 2, # Отметил сам (ждет подтверждения)
    verified: 3        # Подтверждено менеджером
  }
  
  validates :user_id, uniqueness: { scope: :skill_id }
  
  scope :pending_verification, -> { where(status: :self_completed) }
  scope :verified, -> { where(status: :verified) }
  
  # Helper методы
  def pending_verification?
    self_completed? && verified_by.nil?
  end
  
  def verify!(admin_user)
    update!(
      status: :verified,
      verified_by: admin_user,
      verified_at: Time.current
    )
  end
end
```

---

### 1.3. Создать контроллер UserSkillsController
```bash
rails g controller UserSkills
```

**Routes:**
```ruby
resources :user_skills, only: [:create, :update, :destroy] do
  member do
    patch :mark_completed    # Инженер отмечает "Изучено"
    patch :verify            # Менеджер подтверждает
    patch :reject            # Менеджер отклоняет
  end
end
```

**Контроллер:**
```ruby
class UserSkillsController < ApplicationController
  before_action :set_user_skill, only: [:update, :destroy, :verify, :reject]
  
  # POST /user_skills
  # Инженер начинает изучение навыка
  def create
    @user_skill = current_user.user_skills.build(user_skill_params)
    @user_skill.status = :in_progress
    
    if @user_skill.save
      redirect_back fallback_location: root_path, notice: "Навык добавлен в изучение"
    else
      redirect_back fallback_location: root_path, alert: @user_skill.errors.full_messages.join(", ")
    end
  end
  
  # PATCH /user_skills/:id/mark_completed
  # Инженер отмечает навык как изученный
  def mark_completed
    if @user_skill.update(status: :self_completed, completed_at: Time.current)
      # Отправляем уведомление менеджеру
      notify_admin_for_verification(@user_skill)
      
      redirect_back fallback_location: root_path, notice: "Навык отмечен как изученный. Ожидает подтверждения."
    else
      redirect_back fallback_location: root_path, alert: "Ошибка"
    end
  end
  
  # PATCH /user_skills/:id/verify
  # Менеджер подтверждает навык
  def verify
    authorize_admin!
    
    if @user_skill.verify!(current_user)
      redirect_back fallback_location: dashboard_path, notice: "Навык подтвержден"
    end
  end
  
  # PATCH /user_skills/:id/reject
  # Менеджер отклоняет подтверждение
  def reject
    authorize_admin!
    
    if @user_skill.update(status: :in_progress)
      redirect_back fallback_location: dashboard_path, notice: "Подтверждение отклонено"
    end
  end
  
  private
  
  def set_user_skill
    @user_skill = UserSkill.find(params[:id])
  end
  
  def user_skill_params
    params.require(:user_skill).permit(:skill_id, :notes)
  end
  
  def authorize_admin!
    # Проверяем, что текущий пользователь - админ в организации
    unless current_user.admin_of?(@user_skill.user.organizations.first)
      redirect_back fallback_location: root_path, alert: "Доступ запрещен"
    end
  end
  
  def notify_admin_for_verification(user_skill)
    # TODO: Создать Notification или отправить email админу
  end
end
```

---

### 1.4. Обновить roadmap для отслеживания прогресса

**View: `app/views/roadmaps/index.html.erb`**

Добавить в Stimulus контроллер возможность отмечать навыки:

```javascript
// app/javascript/controllers/roadmap_controller.js

export default class extends Controller {
  // ... existing code ...
  
  // Новый action для отметки навыка
  markCompleted(event) {
    const key = event.params.key
    const skillId = event.params.skillId
    
    // Отправляем POST запрос на сервер
    fetch('/user_skills', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
      },
      body: JSON.stringify({
        user_skill: {
          skill_id: skillId
        }
      })
    })
    .then(response => response.json())
    .then(data => {
      // Визуально отмечаем навык как выполненный
      this.applyStyle(key, true)
    })
  }
}
```

---

## ✅ Phase 2: Dashboard для инженераДавайте сначала проверим, что базовая система работает, а затем продолжим с Phase 2.

---

## 🧪 Тестирование Phase 1

### Чеклист:
- [ ] Создана модель Skill
- [ ] Создана модель UserSkill
- [ ] Seeds для базовых навыков
- [ ] Инженер может отметить навык "Изучено"
- [ ] Статус сохраняется в БД
- [ ] Roadmap визуально отображает прогресс

### Команды для тестирования:
```bash
# Создать тестовые навыки
rails c
> Skill.create!(key: 'modbus-rtu', title: 'Modbus RTU', category: 'protocols', position: 1)
> Skill.create!(key: 'st-language', title: 'ST язык', category: 'languages', position: 2)

# Создать прогресс для пользователя
> user = User.first
> skill = Skill.first
> UserSkill.create!(user: user, skill: skill, status: :in_progress)
```

---

## 📋 Phase 2: Матрица компетенций (Admin Dashboard)

### 2.1. Создать контроллер DashboardController
```bash
rails g controller Dashboard index
```

**Routes:**
```ruby
get 'dashboard', to: 'dashboard#index'
get 'dashboard/team_matrix', to: 'dashboard#team_matrix' # Для админов
```

**Контроллер:**
```ruby
class DashboardController < ApplicationController
  def index
    if current_user.free_agent?
      # Студент → редирект на публичный roadmap с paywall
      redirect_to plc_developer_path
    elsif current_user.admin_anywhere?
      # Менеджер → матрица компетенций команды
      @organization = current_user.admin_organizations.first
      render :team_matrix
    else
      # Обычный инженер → личный дашборд
      @user_skills = current_user.user_skills.includes(:skill)
      @progress = calculate_progress
      render :member_dashboard
    end
  end
  
  def team_matrix
    @organization = current_user.admin_organizations.first
    authorize_admin!(@organization)
    
    @members = @organization.users.includes(:user_skills)
    @skills = Skill.ordered
    
    # Создаем матрицу: user_id => skill_id => status
    @matrix = build_skills_matrix(@members, @skills)
  end
  
  private
  
  def build_skills_matrix(members, skills)
    matrix = {}
    members.each do |member|
      matrix[member.id] = {}
      skills.each do |skill|
        user_skill = member.user_skills.find_by(skill: skill)
        matrix[member.id][skill.id] = user_skill&.status || 'not_started'
      end
    end
    matrix
  end
  
  def calculate_progress
    total = Skill.count
    completed = current_user.user_skills.verified.count
    (completed.to_f / total * 100).round
  end
end
```

---

### 2.2. View для матрицы компетенций

**`app/views/dashboard/team_matrix.html.erb`:**
```erb
<div class="min-h-screen bg-gray-50 py-8">
  <div class="max-w-7xl mx-auto px-4">
    
    <!-- Header -->
    <div class="flex justify-between items-center mb-8">
      <div>
        <h1 class="text-3xl font-bold text-gray-900">Матрица компетенций</h1>
        <p class="text-gray-600 mt-1"><%= @organization.name %></p>
      </div>
      <button class="px-4 py-2 bg-indigo-600 text-white rounded-lg font-semibold hover:bg-indigo-700">
        + Пригласить сотрудника
      </button>
    </div>
    
    <!-- Matrix Table -->
    <div class="bg-white rounded-lg shadow overflow-x-auto">
      <table class="min-w-full divide-y divide-gray-300">
        <thead class="bg-gray-50">
          <tr>
            <th class="sticky left-0 z-20 bg-gray-50 px-6 py-3 text-left text-sm font-semibold text-gray-900 border-r border-gray-200">
              Навык
            </th>
            <% @members.each do |member| %>
              <th class="px-6 py-3 text-center text-sm font-semibold text-gray-900">
                <%= member.email_address.split('@').first %>
              </th>
            <% end %>
          </tr>
        </thead>
        <tbody class="divide-y divide-gray-200 bg-white">
          <% @skills.each do |skill| %>
            <tr>
              <td class="sticky left-0 z-10 bg-white px-6 py-4 text-sm font-medium text-gray-900 border-r border-gray-200">
                <%= skill.title %>
              </td>
              <% @members.each do |member| %>
                <td class="px-6 py-4 text-center">
                  <%= render 'status_indicator', user: member, skill: skill, status: @matrix[member.id][skill.id] %>
                </td>
              <% end %>
            </tr>
          <% end %>
        </tbody>
      </table>
    </div>
    
  </div>
</div>
```

**Partial `_status_indicator.html.erb`:**
```erb
<%
  status_colors = {
    'not_started' => 'bg-gray-300',
    'in_progress' => 'bg-yellow-400',
    'self_completed' => 'bg-orange-400',
    'verified' => 'bg-green-500'
  }
  
  color = status_colors[status] || 'bg-gray-200'
  
  user_skill = user.user_skills.find_by(skill: skill)
%>

<div class="group relative inline-block">
  <!-- Status Circle -->
  <span class="inline-flex h-8 w-8 items-center justify-center rounded-full <%= color %> cursor-pointer transition-transform hover:scale-110">
    <% if status == 'verified' %>
      <svg class="h-4 w-4 text-white" fill="currentColor" viewBox="0 0 20 20">
        <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" />
      </svg>
    <% elsif status == 'self_completed' %>
      <svg class="h-4 w-4 text-white" fill="currentColor" viewBox="0 0 20 20">
        <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm1-11a1 1 0 10-2 0v2H7a1 1 0 100 2h2v2a1 1 0 102 0v-2h2a1 1 0 100-2h-2V7z" />
      </svg>
    <% end %>
  </span>
  
  <!-- Tooltip -->
  <% if user_skill.present? %>
    <div class="invisible group-hover:visible absolute z-10 w-64 p-3 mt-1 text-xs text-white bg-gray-900 rounded-md shadow-lg -translate-x-1/2 left-1/2 whitespace-normal">
      <p class="font-semibold"><%= user.email_address %></p>
      <p class="text-gray-400 mt-1">
        Статус: <%= t("user_skill.status.#{status}") %>
      </p>
      <% if user_skill.completed_at %>
        <p class="text-gray-400">Отмечено: <%= user_skill.completed_at.strftime('%d.%m.%Y') %></p>
      <% end %>
      <% if user_skill.verified_at %>
        <p class="text-green-400">Подтверждено: <%= user_skill.verified_at.strftime('%d.%m.%Y') %></p>
      <% end %>
    </div>
  <% end %>
</div>
```

---

## 🎯 Следующие шаги:

1. Реализовать Phase 1 (базовые навыки)
2. Протестировать
3. Реализовать Phase 2 (матрица для администраторов)
4. Добавить уведомления
5. Реализовать инвайты
6. Добавить корпоративные материалы
7. Paywall для студентов

**Хочешь начать с Phase 1 прямо сейчас?**
