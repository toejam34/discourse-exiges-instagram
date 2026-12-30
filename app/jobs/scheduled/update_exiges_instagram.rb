# frozen_string_literal: true

module Jobs
  class UpdateExigesInstagram < ::Jobs::Scheduled
    every 30.minutes
    cluster_concurrency 1

    def execute(_args)
      return if !SiteSetting.exiges_instagram_enabled
      return if SiteSetting.exiges_instagram_account_id.blank?
      return if SiteSetting.exiges_instagram_access_token.blank?
      return if DiscourseExigesInstagram::State.warned?

      topic = Topic.find_by(id: SiteSetting.exiges_instagram_topic_id)
      return if topic.nil?

      client =
        DiscourseExigesInstagram::Client.new(
          SiteSetting.exiges_instagram_account_id,
          SiteSetting.exiges_instagram_access_token,
        )
      DiscourseExigesInstagram::Publisher.publish(client.media, topic)
    rescue DiscourseExigesInstagram::Client::TokenError
      warn_admins
    rescue DiscourseExigesInstagram::Client::Error => e
      Rails.logger.warn("Instagram feed: #{e.message}")
    end

    private

    # Asks once. Entering a new token starts the feed again.
    def warn_admins
      PostCreator.create!(
        Discourse.system_user,
        title: I18n.t("exiges_instagram.warning_title"),
        raw: I18n.t("exiges_instagram.warning_body", base_url: Discourse.base_url),
        archetype: Archetype.private_message,
        target_group_names: Group[:admins].name,
        skip_validations: true,
      )
      DiscourseExigesInstagram::State.warned = true
    end
  end
end
