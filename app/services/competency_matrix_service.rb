# frozen_string_literal: true

# Сервис для построения матрицы компетенций и поиска экспертов
class CompetencyMatrixService
  def initialize(organization, filters = {})
    @organization = organization
    @filters = filters
  end
  
  # Основные данные для матрицы
  def matrix_data
    {
      employees: employees,
      skills: skills,
      competencies: competencies_map,
      statistics: calculate_statistics,
      categories: skill_categories
    }
  end
  
  # Поиск экспертов по навыку
  def find_experts(skill_id, min_level: 3)
    UserProgress.joins(:user)
                .where(skill_id: skill_id)
                .where('competency_level >= ?', min_level)
                .where(users: { id: @organization.users.pluck(:id) })
                .includes(:user, :skill)
                .order(competency_level: :desc, updated_at: :desc)
  end
  
  # Статистика по компетенциям для конкретного сотрудника
  def employee_stats(user)
    progresses = UserProgress.where(user: user, skill_id: skills.pluck(:id))
    
    {
      achieved: progresses.where('competency_level >= 3').count,
      total: skills.count,
      expiring_soon: progresses.expiring_soon.count,
      expired: progresses.expired.count
    }
  end
  
  # Пробелы в компетенциях (Gap Analysis)
  def competency_gaps
    requirements = PositionRequirement.where(organization: @organization)
                                     .includes(:skill)
    
    gaps = []
    
    employees.each do |employee|
      employee_progresses = competencies_map[employee.id] || {}
      
      requirements.each do |req|
        progress = employee_progresses[req.skill_id]
        current_level = progress&.competency_level || 0
        
        if current_level < req.required_level
          gaps << {
            employee: employee,
            skill: req.skill,
            required_level: req.required_level,
            current_level: current_level,
            gap: req.required_level - current_level,
            mandatory: req.mandatory
          }
        end
      end
    end
    
    gaps.sort_by { |g| [-g[:gap], g[:mandatory] ? 0 : 1] }
  end
  
  private
  
  def employees
    @employees ||= begin
      users = @organization.users.includes(:user_progresses, :memberships)
      
      # Применяем фильтры если есть
      users = users.joins(:memberships).where(memberships: { role: @filters[:role] }) if @filters[:role].present?
      
      users.order(:email_address)
    end
  end
  
  def skills
    @skills ||= begin
      skills = Skill.includes(:skill_category).order('skill_categories.position, skills.position')
      
      # Фильтр по категории
      skills = skills.where(skill_category_id: @filters[:category_id]) if @filters[:category_id].present?
      
      skills
    end
  end
  
  def skill_categories
    @skill_categories ||= SkillCategory.where(id: skills.pluck(:skill_category_id).compact.uniq).ordered
  end
  
  def competencies_map
    @competencies_map ||= begin
      # Создаем хеш: { user_id => { skill_id => user_progress } }
      UserProgress.where(user_id: employees.pluck(:id), skill_id: skills.pluck(:id))
                  .includes(:skill)
                  .group_by(&:user_id)
                  .transform_values { |progresses| progresses.index_by(&:skill_id) }
    end
  end
  
  def calculate_statistics
    all_progresses = competencies_map.values.flat_map(&:values)
    
    # Фильтруем только записи с компетенциями (уровень > 0)
    progresses_with_competency = all_progresses.select { |p| p.competency_level.to_i > 0 }
    
    {
      total_competencies: progresses_with_competency.count,
      achieved: all_progresses.count { |p| p.competency_level.to_i >= 3 },
      experts: all_progresses.count { |p| p.competency_level.to_i >= 4 },
      expiring_soon: all_progresses.count(&:certificate_expiring_soon?),
      expired: all_progresses.count(&:certificate_expired?),
      average_level: progresses_with_competency.any? ? (progresses_with_competency.sum { |p| p.competency_level.to_i }.to_f / progresses_with_competency.count).round(1) : 0
    }
  end
end
