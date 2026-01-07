class OrganizationsController < ApplicationController
  # Используем новый dashboard layout для всех действий в этом контроллере
  layout "dashboard"

  # Обратный вызов (callback) для поиска организации по ID перед действиями show, edit, update, destroy
  before_action :set_organization, only: %i[ show edit update destroy ]

  # GET /organizations
  # Список всех организаций
  def index
    @organizations = Organization.all
  end

  # GET /organizations/1
  # Просмотр конкретной организации
  def show
  end

  # GET /organizations/new
  # Форма создания новой организации
  def new
    @organization = Organization.new
  end

  # GET /organizations/1/edit
  # Форма редактирования существующей организации
  def edit
  end

  # POST /organizations
  # Создание организации в базе данных
  def create
    @organization = Organization.new(organization_params)

    respond_to do |format|
      if @organization.save
        format.html { redirect_to @organization, notice: "Организация успешно создана." }
        format.json { render :show, status: :created, location: @organization }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @organization.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /organizations/1
  # Обновление данных организации
  def update
    respond_to do |format|
      if @organization.update(organization_params)
        format.html { redirect_to @organization, notice: "Организация успешно обновлена.", status: :see_other }
        format.json { render :show, status: :ok, location: @organization }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @organization.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /organizations/1
  # Удаление организации
  def destroy
    @organization.destroy!

    respond_to do |format|
      format.html { redirect_to organizations_path, notice: "Организация успешно удалена.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Находит организацию по ID из параметров URL
    def set_organization
      @organization = Organization.find(params[:id])
    end

    # Strong Parameters: разрешаем только безопасные параметры для создания/обновления
    def organization_params
      params.require(:organization).permit(:name, :inn, :paid_until, :tier)
    end
end
