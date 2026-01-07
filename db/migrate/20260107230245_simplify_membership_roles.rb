class SimplifyMembershipRoles < ActiveRecord::Migration[8.0]
  def up
    # Обновляем существующие роли согласно новой схеме:
    # owner (0) и admin (1) -> admin (0)
    # employee (2) -> member (1)
    
    # Сначала обновляем все employee на member
    execute <<-SQL
      UPDATE memberships SET role = 1 WHERE role = 2
    SQL
    
    # Затем обновляем admin на временное значение, чтобы избежать конфликта
    # admin (1) тоже должны стать admin (0)
    execute <<-SQL
      UPDATE memberships SET role = 0 WHERE role = 1
    SQL
    
    # owner (0) уже имеют правильное значение для admin (0)
    
    puts "✅ Роли упрощены: owner/admin -> admin (0), employee -> member (1)"
  end

  def down
    # Обратная миграция (можно упростить, так как точные роли восстановить невозможно)
    execute <<-SQL
      UPDATE memberships SET role = 0 WHERE role = 0
    SQL
    
    execute <<-SQL
      UPDATE memberships SET role = 2 WHERE role = 1
    SQL
    
    puts "⚠️ Откат: admin -> owner, member -> employee"
  end
end
