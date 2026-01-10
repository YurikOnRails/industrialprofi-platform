# Конфигурация Inertia.js для Rails
# Документация: https://github.com/inertiajs/inertia-rails
InertiaRails.configure do |config|
  # Версия assets для кэша (обновляется при изменении frontend)
  config.version = ViteRuby.digest
end

# Примечание: Shared data настраивается в ApplicationController через inertia_share
