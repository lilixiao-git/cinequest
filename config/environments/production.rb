require "active_support/core_ext/integer/time"

Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # Code is not reloaded between requests.
  config.eager_load = true

  # Full error reports are disabled and caching is turned on.
  config.consider_all_requests_local = false
  config.action_controller.perform_caching = true

  # Action Cable settings
  config.action_cable.url = "wss://#{ENV['HEROKU_APP_NAME']}.herokuapp.com/cable"
  config.action_cable.allowed_request_origins = [
    "https://#{ENV['HEROKU_APP_NAME']}.herokuapp.com"
  ]

  # Serving static files
  config.public_file_server.enabled = ENV["RAILS_SERVE_STATIC_FILES"].present? || ENV["RAILS_ENV"] == "production"
  
  # SSL Configuration
  config.force_ssl = true
  config.ssl_options = { redirect: { exclude: ->(request) { request.path == "/up" } } }
  # Logging configuration
  config.logger = ActiveSupport::Logger.new(STDOUT)
                     .tap  { |logger| logger.formatter = ::Logger::Formatter.new }
                     .then { |logger| ActiveSupport::TaggedLogging.new(logger) }

  config.log_tags = [:request_id]
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")

  # Active Storage settings
  config.active_storage.service = :local

  # Enable locale fallbacks for I18n
  config.i18n.fallbacks = true

  # Do not dump schema after migrations
  config.active_record.dump_schema_after_migration = false

  # Assets
  config.assets.css_compressor = nil
  config.assets.initialize_on_precompile = false

  # Uncomment and configure hosts as needed
  # config.hosts = [ "example.com", /.*\.example\.com/ ]
end
