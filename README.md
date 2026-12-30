# Exiges Instagram

Adds new posts from the forum's own Instagram account to a topic you choose. Each
post is Instagram's own embed with its caption, so nothing is copied to the forum
and the credit stays with it. If a post is deleted on Instagram, its embed stops
working too.

This is [discourse-instagram-feed](https://github.com/toejam34/discourse-instagram-feed)
under its own name, with its own settings. The only differences in how it works are
that captions are shown and that it has British English texts.

- The forum looks for new posts every 30 minutes.
- When a post was reshared with the Reshare app, a link names the original owner.
- Emails and digests show a link instead of the embed.
- If the access token stops working, the admins get a message.
- Instagram may set its own cookies for people who view the topic.

## Install

1. Add the plugin to the container's yml file, next to your other plugins:

   ```yaml
   - git clone https://github.com/toejam34/discourse-exiges-instagram.git
   ```

2. Rebuild the container.

## Connect Instagram

The account must be a Creator or Business account in a Meta business portfolio.
An app that reads only your own account needs no review by Meta.

1. In Meta's [developer dashboard](https://developers.facebook.com/apps/), create
   an app with the use case "Manage messaging & content on Instagram" and connect
   it to the portfolio.
2. In the use case, add the permission `instagram_basic` and add the account as an
   Instagram Tester. Then, in Facebook Login for Business, create a configuration
   with a system-user token that never expires, Instagram accounts as the only
   asset and `instagram_basic` as the only permission.
3. Under "API setup with Unified login", select the configuration and generate a
   token for the account. Meta shows it once, so keep it private.
4. On the forum, search the admin settings for `exiges_instagram`. Enter:
   - the account's ID, shown below its name where you generate the token
   - the token
   - the number of the topic, which is the last part of its address
5. Turn on `exiges_instagram_enabled`.

Nothing is added if the topic is deleted. Choose another one to carry on.
