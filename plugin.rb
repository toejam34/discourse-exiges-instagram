# frozen_string_literal: true

# name: discourse-exiges-instagram
# about: Shows new posts from the forum's own Instagram account in a topic, embedded from Instagram
# version: 0.3.0
# authors: Andy
# url: https://github.com/toejam34/discourse-exiges-instagram
# required_version: 2027.1.0-latest

enabled_site_setting :exiges_instagram_enabled

register_asset "stylesheets/exiges-instagram.scss"

module ::DiscourseExigesInstagram
  PLUGIN_NAME = "discourse-exiges-instagram"
end

require_relative "lib/discourse_exiges_instagram/engine"

after_initialize do
  # A new token gets a fresh chance after a warning.
  on(:site_setting_changed) do |name, _old_value, _new_value|
    DiscourseExigesInstagram::State.warned = false if name == :exiges_instagram_access_token
  end
end
