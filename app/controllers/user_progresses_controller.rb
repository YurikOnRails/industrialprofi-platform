# Контроллер для управления прогрессом пользователя по навыкам
# 
# Основные функции:
# - Инженер: начать изучение, отметить как изученное
# - Менеджер: подтверждать или отклонять навыки своей команды
class UserProgressesController < ApplicationController
  # Проверяем, что пользователь залогинен для всех действий
  before_action :require_authentication
  
  # Загружаем прогресс для действий, где он нужен
  before_action :set_user_progress, only: [:update, :destroy, :verify, :reject]
  
  # Проверяем права админа для действий подтверждения
  before_action :authorize_admin!, only: [:verify, :reject]
  
  # ============================================================
  # ДЕЙСТВИЯ ДЛЯ ИНЖЕНЕРА (MEMBER)
  # ============================================================
  
  # POST /user_progresses
  # Инженер начинает изучение навыка
  def create
    @skill = Skill.find(params[:skill_id])
    
    # Проверяем, нет ли уже прогресса по этому навыку
    @user_progress = current_user.user_progresses.find_or_initialize_by(skill: @skill)
    
    if @user_progress.new_record?
      @user_progress.status = :in_progress
      
      if @user_progress.save
        flash[:notice] = "Навык '#{@skill.title}' добавлен в изучение"
      else
        flash[:alert] = "Ошибка: #{@user_progress.errors.full_messages.join(', ')}"
      end
    else
      flash[:alert] = "Вы уже изучаете этот навык"
    end
    
    redirect_back fallback_location: plc_developer_path
  end
  
  # PATCH /user_progresses/:id/mark_completed
  # Инженер отмечает навык как изученный (требует подтверждения менеджера)
  def mark_completed
    # Проверяем, что это прогресс текущего пользователя
    unless @user_progress.user == current_user
      flash[:alert] = "Доступ запрещен"
      return redirect_back fallback_location: root_path
    end
    
    if @user_progress.update(status: :submitted, completed_at: Time.current)
      # Отправляем уведомление менеджеру организации
      notify_admin_for_verification(@user_progress)
      
      flash[:notice] = "Навык '#{@user_progress.skill.title}' отмечен как изученный. Ожидает подтверждения менеджера."
    else
      flash[:alert] = "Ошибка при сохранении"
    end
    
    redirect_back fallback_location: plc_developer_path
  end
  
  # DELETE /user_progresses/:id
  # Инженер удаляет навык из своего списка (сброс прогресса)
  def destroy
    # Проверяем, что это прогресс текущего пользователя
    unless @user_progress.user == current_user
      flash[:alert] = "Доступ запрещен"
      return redirect_back fallback_location: root_path
    end
    
    skill_title = @user_progress.skill.title
    @user_progress.destroy
    
    flash[:notice] = "Навык '#{skill_title}' удален из вашего списка"
    redirect_back fallback_location: plc_developer_path
  end
  
  # ============================================================
  # ДЕЙСТВИЯ ДЛЯ МЕНЕДЖЕРА (ADMIN)
  # ============================================================
  
  # PATCH /user_progresses/:id/verify
  # Менеджер подтверждает изучение навыка сотрудником
  def verify
    if @user_progress.verify!(current_user)
      # TODO: Отправить уведомление сотруднику о подтверждении
      flash[:notice] = "Навык '#{@user_progress.skill.title}' подтвержден для #{@user_progress.user.email_address}"
    else
      flash[:alert] = "Ошибка при подтверждении"
    end
    
    redirect_back fallback_location: dashboard_path
  end
  
  # PATCH /user_progresses/:id/reject
  # Менеджер отклоняет подтверждение навыка (требует доработки)
  def reject
    if @user_progress.reject!
      # TODO: Отправить уведомление сотруднику об отклонении
      flash[:notice] = "Подтверждение отклонено. Сотрудник может доработать навык."
    else
      flash[:alert] = "Ошибка при отклонении"
    end
    
    redirect_back fallback_location: dashboard_path
  end
  
  private
  
  # ============================================================
  # ПРИВАТНЫЕ МЕТОДЫ
  # ============================================================
  
  # Загружаем прогресс по ID
  def set_user_progress
    @user_progress = UserProgress.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    flash[:alert] = "Прогресс не найден"
    redirect_to root_path
  end
  
  # Проверяем, что текущий пользователь - админ в организации сотрудника
  # Это позволяет менеджеру подтверждать навыки только своих подчиненных
  def authorize_admin!
    # Получаем организации, где текущий юзер - админ
    admin_org_ids = current_user.admin_organizations.pluck(:id)
    
    # Получаем организации сотрудника, чей прогресс мы проверяем
    employee_org_ids = @user_progress.user.organizations.pluck(:id)
    
    # Проверяем пересечение (есть ли общие организации)
    has_access = (admin_org_ids & employee_org_ids).any?
    
    unless has_access
      flash[:alert] = "Доступ запрещен. Вы можете подтверждать навыки только сотрудников вашей организации."
      redirect_back fallback_location: root_path
    end
  end
  
  # Проверяем, что пользователь залогинен
  def require_authentication
    unless current_user
      flash[:alert] = "Необходимо войти в систему"
      redirect_to new_session_path
    end
  end
  
  # Отправляем уведомление админу о необходимости подтверждения
  # TODO: Реализовать через ActionMailer или систему уведомлений
  def notify_admin_for_verification(user_progress)
    # Находим админов организации пользователя
    user_orgs = user_progress.user.organizations
    
    user_orgs.each do |org|
      # Получаем всех админов этой организации
      admins = org.users.joins(:memberships)
                       .where(memberships: { organization_id: org.id, role: :admin })
      
      admins.each do |admin|
        # TODO: Отправить email или создать Notification
        # NotificationMailer.skill_verification_needed(admin, user_progress).deliver_later
        Rails.logger.info "📧 Уведомление админу #{admin.email_address} о подтверждении навыка #{user_progress.skill.title} для #{user_progress.user.email_address}"
      end
    end
  end
  
  # Strong parameters для безопасности
  def user_progress_params
    params.require(:user_progress).permit(:skill_id, :notes)
  end
end
