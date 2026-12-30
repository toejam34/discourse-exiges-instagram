# frozen_string_literal: true

module ExigesInstagram
  # Adds the forum's new Instagram posts to one topic, oldest first. Each is a
  # link that the browser turns into Instagram's own embed, so nothing is copied.
  class Importer
    REFRESH_EVERY = 7.days
    PERMALINK = %r{\Ahttps://www\.instagram\.com/(?:[\w.]+/)?(?:p|reel|tv)/[\w-]+/?\z}

    def run
      return if !SiteSetting.exiges_instagram_enabled

      import
      store.remove("problem")
    rescue TemporaryError => e
      log(e.message)
    rescue Problem => e
      log(e.message)
      tell_admins(e)
    end

    private

    def import
      if SiteSetting.exiges_instagram_access_token.blank?
        raise Problem.new(:token, I18n.t("exiges_instagram.problems.token"))
      end
      if chosen_topic_id
        start_in_chosen_topic
      elsif !Category.exists?(id: SiteSetting.exiges_instagram_category.to_i)
        raise Problem.new(:category, I18n.t("exiges_instagram.problems.category"))
      end

      refresh_token_if_due

      media =
        Client.new(SiteSetting.exiges_instagram_access_token).recent_media(
          SiteSetting.exiges_instagram_username,
        )
      new_items(media).each { |item| add_post(item) }
    end

    def new_items(media)
      items =
        media.select { |item| item["permalink"]&.match?(PERMALINK) }.sort_by { published_at(_1) }
      last = store.get("last_posted_at")
      return items.last(SiteSetting.exiges_instagram_first_posts) if last.blank?

      items.select { |item| published_at(item) > Time.zone.parse(last) }
    end

    def published_at(item)
      Time.zone.parse(item["timestamp"])
    end

    def add_post(item)
      link = I18n.t("exiges_instagram.link")
      PostCreator.create!(
        Discourse.system_user,
        topic_id: topic.id,
        raw: "[wrap=instagram-post]\n[#{link}](#{item["permalink"]})\n[/wrap]",
        skip_validations: true,
      )
      store.set("last_posted_at", published_at(item).iso8601)
    end

    def chosen_topic_id
      SiteSetting.exiges_instagram_topic.to_i.nonzero?
    end

    # A newly chosen topic starts with the most recent posts, like a new one.
    def start_in_chosen_topic
      if !Topic.exists?(id: chosen_topic_id)
        raise Problem.new(:topic, I18n.t("exiges_instagram.problems.topic"))
      end
      return if store.get("topic_id") == chosen_topic_id

      store.remove("last_posted_at")
      store.set("topic_id", chosen_topic_id)
    end

    # Made with the first post if none is chosen. An admin can move or rename it.
    def topic
      existing = Topic.find_by(id: store.get("topic_id"))
      return existing if existing

      username = SiteSetting.exiges_instagram_username.delete_prefix("@")
      post =
        PostCreator.create!(
          Discourse.system_user,
          title: I18n.t("exiges_instagram.topic_title", site: SiteSetting.title),
          raw:
            I18n.t("exiges_instagram.topic_intro", url: "https://www.instagram.com/#{username}/"),
          category: SiteSetting.exiges_instagram_category.to_i,
          skip_validations: true,
        )
      store.set("topic_id", post.topic_id)
      post.topic
    end

    # Instagram Login tokens stop working after 60 days unless refreshed.
    def refresh_token_if_due
      token = SiteSetting.exiges_instagram_access_token
      client = Client.new(token)
      return if !client.refreshable?

      state = store.get("token") || {}
      if state["digest"] != digest(token)
        remember_token(token)
      elsif Time.zone.parse(state["since"]) < REFRESH_EVERY.ago
        new_token = client.refresh_token
        SiteSetting.exiges_instagram_access_token = new_token
        remember_token(new_token)
      end
    end

    def remember_token(token)
      store.set("token", { digest: digest(token), since: Time.zone.now.iso8601 })
    end

    def digest(token)
      Digest::SHA256.hexdigest(token)
    end

    # Once for each kind of problem, until the feed has worked again.
    def tell_admins(problem)
      return if store.get("problem") == problem.key

      PostCreator.create!(
        Discourse.system_user,
        archetype: Archetype.private_message,
        target_group_names: Group[:admins].name,
        title: I18n.t("exiges_instagram.problem_title"),
        raw:
          I18n.t(
            "exiges_instagram.problem_body",
            problem: problem.message,
            base_url: Discourse.base_url,
          ),
        skip_validations: true,
      )
      store.set("problem", problem.key)
    end

    def store
      @store ||= PluginStore.new(PLUGIN_NAME)
    end

    def log(message)
      Rails.logger.warn("Exiges Instagram feed: #{message}")
    end
  end
end
