require_relative "boot"

require "rails/all"
require "importmap-rails"


# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module LavaJatoApp
  class Application < Rails::Application
    config.load_defaults 7.1
    config.i18n.default_locale = :'pt-BR'
    config.i18n.available_locales = [:'pt-BR', :en]
    config.i18n.load_path += Dir[Rails.root.join('config', 'locales', '**', '*.{rb,yml}')]
    config.autoload_lib(ignore: %w(assets tasks))
  end
end
