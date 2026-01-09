class ProgressService
  def initialize(user)
    @user = user
  end

  # Получить статус навыка для пользователя
  # Возвращает: :not_started, :in_progress, :submitted, :completed
  def status_for(skill)
    # Используем кэширование в памяти контроллера если нужно, но пока прямой запрос
    progress = @user.user_progresses.find_by(skill: skill)
    progress&.status&.to_sym || :not_started
  end

  # Отметить навык как "Сделано" (или снять отметку)
  # Возвращает обновленный объект прогресса
  def toggle_completion!(skill)
    progress = @user.user_progresses.find_or_initialize_by(skill: skill)
    
    if progress.completed? || progress.submitted?
      # Если уже готово - сбрасываем (или делаем логику "нельзя отменить", зависит от требований)
      # Пока разрешаем сбрасывать в ноль
      progress.destroy
      nil
    else
      # Отмечаем как "Ждет проверки" (submitted) или сразу "Готово" (completed)
      # Для самообучения сразу completed, для корпоративного - submitted.
      # Сделаем пока submitted как дефолт, но если нет верификатора - completed?
      # Упростим: для MVP сразу completed (самоконтроль)
      progress.status = :completed
      progress.save!
      progress
    end
  end

  # Посчитать % выполнения карты
  def calculate_roadmap_completion(roadmap)
    total_skills = roadmap.topics.joins(:skills).count
    return 0 if total_skills.zero?

    completed_skills = @user.user_progresses
                            .joins(skill: :topic)
                            .where(topics: { roadmap_id: roadmap.id })
                            .where(status: [:submitted, :completed])
                            .count
    
    (completed_skills.to_f / total_skills * 100).round
  end
end
