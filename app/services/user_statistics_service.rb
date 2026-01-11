# frozen_string_literal: true

# Сервис для вычисления статистики пользователя
# Инкапсулирует всю логику подсчета метрик dashboard
class UserStatisticsService
  def initialize(user)
    @user = user
  end

  # Возвращает все статистики для dashboard одним вызовом
  def dashboard_stats
    {
      completed_skills_count: completed_skills_count,
      pending_verification_count: pending_verification_count,
      average_difficulty: average_difficulty
    }
  end

  # Количество завершенных навыков (с мемоизацией)
  def completed_skills_count
    @completed_skills_count ||= @user.user_progresses.completed.count
  end

  # Количество навыков на проверке
  def pending_verification_count
    @pending_verification_count ||= @user.user_progresses.pending_verification.count
  end

  # Средняя сложность изученных навыков (оптимизированный запрос)
  def average_difficulty
    @average_difficulty ||= calculate_average_difficulty
  end

  private

  def calculate_average_difficulty
    # Используем один запрос вместо загрузки всех записей в память
    avg = @user.user_progresses
                .completed
                .joins(:skill)
                .average('skills.difficulty')
    
    avg ? avg.round(1) : 0
  end
end
