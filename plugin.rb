# frozen_string_literal: true

# name: discourse-exiges-instagram
# about: Shows new posts from the Exiges.com Instagram account in one forum topic
# version: 0.2.0
# authors: Andy
# url: https://github.com/toejam34/discourse-exiges-instagram

enabled_site_setting :exiges_instagram_enabled

register_asset "stylesheets/exiges-instagram.scss"

module ::ExigesInstagram
  PLUGIN_NAME = "discourse-exiges-instagram"
end

after_initialize do
  require_relative "lib/exiges_instagram/client"
  require_relative "lib/exiges_instagram/importer"
  require_relative "app/jobs/scheduled/exiges_instagram_import"
end
