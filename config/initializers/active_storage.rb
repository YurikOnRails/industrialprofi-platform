# config/initializers/active_storage.rb

Rails.application.config.after_initialize do
  # Используем libvips для быстрой обработки изображений (быстрее ImageMagick)
  Rails.application.config.active_storage.variant_processor = :vips
  
  # Автоматическая очистка вариантов при удалении оригинала
  Rails.application.config.active_storage.track_variants = true
  
  # Максимальный размер файла для предварительного просмотра
  Rails.application.config.active_storage.previewers = [
    ActiveStorage::Previewer::PopplerPDFPreviewer,
    ActiveStorage::Previewer::MuPDFPreviewer,
    ActiveStorage::Previewer::VideoPreviewer
  ]
end
