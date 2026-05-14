require_relative "boot"

require "logger"
require "rails"
require "active_model/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "rails/test_unit/railtie"

Bundler.require(*Rails.groups)

module CoachAllocationApp
  class Application < Rails::Application
    config.load_defaults 6.1
    config.api_only = true

    config.autoload_paths << Rails.root.join("src/modules")
    config.eager_load_paths << Rails.root.join("src/modules")

    config.before_initialize do
      require Rails.root.join("src/main")
    end
  end
end
