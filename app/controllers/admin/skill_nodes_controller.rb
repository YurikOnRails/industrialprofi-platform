# Контроллер для администрирования навыков (CRUD операции)
module Admin
  class SkillNodesController < ApplicationController
    # Требуем аутентификацию для доступа к админке
    before_action :set_skill_node, only: [:show, :edit, :update, :destroy]
    
    # GET /admin/skill_nodes
    # Список всех навыков
    def index
      @skill_nodes = SkillNode.ordered
    end
    
    # GET /admin/skill_nodes/new
    # Форма создания нового навыка
    def new
      @skill_node = SkillNode.new
    end
    
    # POST /admin/skill_nodes
    # Создание нового навыка
    def create
      @skill_node = SkillNode.new(skill_node_params)
      
      if @skill_node.save
        redirect_to admin_skill_nodes_path, notice: "Навык '#{@skill_node.title}' успешно создан!"
      else
        render :new, status: :unprocessable_entity
      end
    end
    
    # GET /admin/skill_nodes/:id/edit
    # Форма редактирования навыка
    def edit
    end
    
    # PATCH/PUT /admin/skill_nodes/:id
    # Обновление навыка
    def update
      if @skill_node.update(skill_node_params)
        redirect_to admin_skill_nodes_path, notice: "Навык '#{@skill_node.title}' успешно обновлен!"
      else
        render :edit, status: :unprocessable_entity
      end
    end
    
    # DELETE /admin/skill_nodes/:id
    # Удаление навыка
    def destroy
      title = @skill_node.title
      @skill_node.destroy
      redirect_to admin_skill_nodes_path, notice: "Навык '#{title}' удален."
    end
    
    private
    
    # Находим навык по ID
    def set_skill_node
      @skill_node = SkillNode.find(params[:id])
    end
    
    # Strong parameters для безопасности
    def skill_node_params
      params.require(:skill_node).permit(:key, :title, :content, :position_data)
    end
  end
end
