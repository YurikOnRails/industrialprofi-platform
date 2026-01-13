# frozen_string_literal: true

# Контроллер для управления допусками сотрудника
#
# UC-6: Ввод данных допуска
# Сотрудник может добавлять, редактировать и просматривать свои допуски
#
# Допуски хранятся в таблице user_progresses с заполненными полями:
# - certificate_number (номер сертификата)
# - certificate_expiry_date (дата окончания)
# - skill.skill_category.is_certificate = true
#
module My
  class PermitsController < ApplicationController
    before_action :require_authentication
    before_action :set_permit, only: [ :edit, :update, :destroy ]

    # GET /my/permits
    # Список всех допусков текущего пользователя
    def index
      @permits = current_user.user_progresses
                             .joins(skill: :skill_category)
                             .where(skill_categories: { is_certificate: true })
                             .includes(:skill)
                             .order(:certificate_expiry_date)

      # Группировка по статусу для удобства отображения
      @expired = @permits.expired
      @expiring_soon = @permits.expiring_soon
      @valid = @permits.valid_certificates
      @pending = @permits.where(status: :submitted)
    end

    # GET /my/permits/new
    # Форма добавления нового допуска
    def new
      @permit = current_user.user_progresses.build
      @permit_skills = available_permit_skills
    end

    # POST /my/permits
    # Создание нового допуска
    def create
      @permit = current_user.user_progresses.build(permit_params)
      @permit.status = :submitted  # Отправляем на проверку руководителю

      if @permit.save
        notify_managers_about_new_permit(@permit)
        redirect_to my_permits_path, notice: "Допуск отправлен на проверку руководителю"
      else
        @permit_skills = available_permit_skills
        render :new, status: :unprocessable_entity
      end
    end

    # GET /my/permits/:id/edit
    # Редактирование допуска (только если не подтверждён)
    def edit
      unless @permit.can_be_edited?
        redirect_to my_permits_path, alert: "Подтверждённый допуск нельзя редактировать"
      end
      @permit_skills = available_permit_skills
    end

    # PATCH /my/permits/:id
    # Обновление допуска
    def update
      unless @permit.can_be_edited?
        return redirect_to my_permits_path, alert: "Подтверждённый допуск нельзя редактировать"
      end

      # При обновлении снова отправляем на проверку
      @permit.status = :submitted
      @permit.verified_by = nil
      @permit.verified_at = nil

      if @permit.update(permit_params)
        notify_managers_about_new_permit(@permit)
        redirect_to my_permits_path, notice: "Допуск обновлён и отправлен на проверку"
      else
        @permit_skills = available_permit_skills
        render :edit, status: :unprocessable_entity
      end
    end

    # DELETE /my/permits/:id
    # Удаление допуска (только если не подтверждён)
    def destroy
      if @permit.can_be_edited?
        @permit.destroy
        redirect_to my_permits_path, notice: "Допуск удалён"
      else
        redirect_to my_permits_path, alert: "Подтверждённый допуск нельзя удалить"
      end
    end

    private

    # Проверка авторизации
    def require_authentication
      unless current_user
        redirect_to new_session_path, alert: "Необходимо войти в систему"
      end
    end

    # Загрузка допуска текущего пользователя
    def set_permit
      @permit = current_user.user_progresses.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      redirect_to my_permits_path, alert: "Допуск не найден"
    end

    # Разрешённые параметры
    def permit_params
      params.require(:user_progress).permit(
        :skill_id,
        :certificate_number,
        :certificate_expiry_date,
        :notes
      )
    end

    # Список навыков-допусков для выпадающего списка
    def available_permit_skills
      Skill.joins(:skill_category)
           .where(skill_categories: { is_certificate: true })
           .order(:title)
    end

    # Уведомление руководителей о новом допуске
    def notify_managers_about_new_permit(permit)
      # Получаем организации пользователя
      current_user.organizations.each do |org|
        org.admins.each do |admin|
          # TODO: Отправить email через NotificationMailer
          Rails.logger.info "📧 Уведомление админу #{admin.email_address} о новом допуске от #{current_user.email_address}"
        end
      end
    end
  end
end
