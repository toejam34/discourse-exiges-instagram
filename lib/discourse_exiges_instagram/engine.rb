# frozen_string_literal: true

module ::DiscourseExigesInstagram
  class Engine < ::Rails::Engine
    engine_name PLUGIN_NAME
    isolate_namespace DiscourseExigesInstagram
    config.autoload_paths << File.join(config.root, "lib")
  end
end
