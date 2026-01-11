# frozen_string_literal: true

# Контроллер для матрицы компетенций (для менеджеров)
class CompetencyMatricesController < ApplicationController
  before_action :require_manager_role
  before_action :set_organization

  def show
    @service = CompetencyMatrixService.new(@organization, filter_params)
    @matrix_data = @service.matrix_data
    @gaps = @service.competency_gaps if params[:show_gaps]
  end

  # Страница сертификатов сотрудников
  def certificates
    @employees = @organization.users.includes(:user_progresses)
    @certificates = UserProgress.joins(:user, skill: :skill_category)
                          .where(users: { id: @employees.pluck(:id) })
                          .where.not(certificate_expiry_date: nil)
                          .includes(:user, :skill)
                          .order(:certificate_expiry_date)
  end

  def find_experts
    @skill = Skill.find(params[:skill_id])
    @experts = CompetencyMatrixService.new(@organization)
                                      .find_experts(@skill.id, min_level: params[:min_level]&.to_i || 3)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "experts_modal_content",
          partial: "competency_matrices/experts_list",
          locals: { experts: @experts, skill: @skill }
        )
      end
    end
  end

  def update_competency
    @progress = UserProgress.find(params[:id])

    if @progress.update(competency_params)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            dom_id(@progress, :cell),
            partial: "competency_matrices/competency_cell",
            locals: { progress: @progress, employee: @progress.user, skill: @progress.skill }
          )
        end
      end
    else
      head :unprocessable_entity
    end
  end

  def create_competency
    @progress = UserProgress.new(
      user_id: params[:user_id],
      skill_id: params[:skill_id],
      status: :in_progress,
      competency_level: params[:competency_level] || 1
    )

    if @progress.save
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            "competency_cell_#{params[:user_id]}_#{params[:skill_id]}",
            partial: "competency_matrices/competency_cell",
            locals: { progress: @progress, employee: @progress.user, skill: @progress.skill }
          )
        end
      end
    else
      head :unprocessable_entity
    end
  end

  private

  def require_manager_role
    redirect_to root_path, alert: "Доступ запрещен" unless Current.user&.admin_anywhere?
  end

  def set_organization
    @organization = Current.user.admin_organizations.first
    redirect_to root_path, alert: "У вас нет организации" unless @organization
  end

  def filter_params
    params.permit(:position, :category_id, :role, :show_gaps)
  end

  def competency_params
    params.require(:user_progress).permit(:competency_level, :certificate_expiry_date, :certificate_number, :required_for_position, :certificate_file)
  end
end

  def find_experts
    @skill = Skill.find(params[:skill_id])
    @experts = CompetencyMatrixService.new(@organization)
                                      .find_experts(@skill.id, min_level: params[:min_level]&.to_i || 3)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "experts_modal_content",
          partial: "competency_matrices/experts_list",
          locals: { experts: @experts, skill: @skill }
        )
      end
    end
  end

  def update_competency
    @progress = UserProgress.find(params[:id])

    if @progress.update(competency_params)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            dom_id(@progress, :cell),
            partial: "competency_matrices/competency_cell",
            locals: { progress: @progress, employee: @progress.user, skill: @progress.skill }
          )
        end
      end
    else
      head :unprocessable_entity
    end
  end

  def create_competency
    @progress = UserProgress.new(
      user_id: params[:user_id],
      skill_id: params[:skill_id],
      status: :in_progress,
      competency_level: params[:competency_level] || 1
    )

    if @progress.save
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            "competency_cell_#{params[:user_id]}_#{params[:skill_id]}",
            partial: "competency_matrices/competency_cell",
            locals: { progress: @progress, employee: @progress.user, skill: @progress.skill }
          )
        end
      end
    else
      head :unprocessable_entity
    end
  end

  private

  def require_manager_role
    redirect_to root_path, alert: "Доступ запрещен" unless Current.user&.admin_anywhere?
  end

  def set_organization
    @organization = Current.user.admin_organizations.first
    redirect_to root_path, alert: "У вас нет организации" unless @organization
  end

  def filter_params
    params.permit(:position, :category_id, :role, :show_gaps)
  end

  def competency_params
    params.require(:user_progress).permit(:competency_level, :permit_expiry_date, :permit_number, :required_for_position)
  end
end
