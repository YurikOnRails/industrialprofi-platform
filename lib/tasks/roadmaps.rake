# frozen_string_literal: true

namespace :roadmaps do
  desc "Импорт всех дорожных карт из YAML файлов"
  task import: :environment do
    puts "\n🗂️  Импорт дорожных карт из YAML"
    puts "=" * 50

    yaml_files = Dir.glob(Rails.root.join("data/roadmaps/*.yaml"))

    if yaml_files.empty?
      puts "⚠️  Нет YAML файлов в data/roadmaps/"
      next
    end

    success_count = 0
    error_count = 0

    yaml_files.each do |file|
      # Пропускаем файлы, начинающиеся с _
      next if File.basename(file).start_with?("_")

      puts "\n📥 #{File.basename(file)}"

      result = Roadmaps::YamlImporter.new(file).import!

      if result[:success]
        puts "   ✅ Успешно"
        success_count += 1
      else
        puts "   ❌ Ошибки: #{result[:errors].join(', ')}"
        error_count += 1
      end
    end

    puts "\n" + "=" * 50
    puts "🎉 Готово! Успешно: #{success_count}, Ошибок: #{error_count}"
  end

  desc "Валидация YAML файлов дорожных карт"
  task validate: :environment do
    puts "\n🔍 Валидация YAML файлов"
    puts "=" * 50

    Dir.glob(Rails.root.join("data/roadmaps/*.yaml")).each do |file|
      next if File.basename(file).start_with?("_")

      begin
        data = YAML.load_file(file, permitted_classes: [ Date, Time, Symbol ])

        # Проверяем обязательные поля
        errors = []
        errors << "Отсутствует meta.slug" unless data.dig("meta", "slug")
        errors << "Отсутствует meta.title" unless data.dig("meta", "title")
        errors << "Отсутствуют skills" unless data["skills"]&.any?

        if errors.empty?
          skill_count = data["skills"]&.count || 0
          puts "✅ #{File.basename(file)} (#{skill_count} навыков)"
        else
          puts "⚠️  #{File.basename(file)}: #{errors.join(', ')}"
        end
      rescue Psych::SyntaxError => e
        puts "❌ #{File.basename(file)}: Синтаксическая ошибка YAML"
        puts "   #{e.message}"
      rescue => e
        puts "❌ #{File.basename(file)}: #{e.message}"
      end
    end
  end

  desc "Список всех импортированных дорожных карт"
  task list: :environment do
    puts "\n📋 Импортированные дорожные карты"
    puts "=" * 50

    Roadmap.includes(:skills).find_each do |roadmap|
      puts "\n🗺️  #{roadmap.title} (#{roadmap.slug})"
      puts "   Навыков: #{roadmap.skills.count}"
      puts "   Описание: #{roadmap.description&.truncate(60)}"
    end
  end
end
