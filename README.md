# Exiges Instagram

New posts from the forum's own Instagram account can be added to one topic. Each
is shown through Instagram, with its caption, so nothing is copied to the forum
and owners credited in the caption keep their credit. It is based on
[discourse-instagram-feed](https://github.com/toejam34/discourse-instagram-feed).
It is off until you turn it on.

## Install

1. Add the plugin to the container's `app.yml`, on a new line below the other
   `git clone` lines:

   ```yaml
   - git clone https://github.com/toejam34/discourse-exiges-instagram.git
   ```

2. Rebuild the container once:

   ```bash
   ./launcher rebuild app
   ```

Later versions can be installed from the forum's `/admin/update` page.

## Connect Instagram

1. The Instagram account must be a Business or Creator account.
2. Make an access token for it with a Meta app. An app that reads only your own
   account needs no review by Meta. Both kinds of token work:
   - **Unified Login / system user** tokens. Give the token the
     `instagram_basic` permission and access to the Instagram account, and set it
     never to expire.
   - **Instagram Login** tokens, which begin with `IG`. The forum renews these
     every week.
3. In the admin panel, search the settings for `exiges_instagram`. Enter the token,
   choose an existing topic for the posts and turn on **exiges instagram enabled**.
   To have a new topic made instead, leave the topic empty and choose a category.

The forum looks for new posts every 30 minutes. A topic it makes can be moved or
renamed. If something needs fixing, such as a token
that Instagram refuses, the admins get a message.

Instagram may set its own cookies for people who view the topic.
