---
name: rails-upgrade-knowledge
description: What changes at each Rails version hop from 5.2 to 8.1, with Ruby minimums and the breaking changes the official upgrade guide calls out. Use when answering questions about a specific Rails version change, such as "what breaks going from 7.0 to 7.1", "which Ruby does Rails 8 need", or "why does button_to now send PATCH".
---

# Rails upgrade knowledge

`references/version-hops.md` holds, for each hop from Rails 5.2 to 8.1:
the Ruby minimum, the changes the official upgrade guide lists, and what to search for in an app to find each one.

How to use it:
- Read only the hops between the app's current version and its target.
- For each item, run the search it gives against the app, and report only items that match this app. Do not paste the whole list.
- The file was checked against https://guides.rubyonrails.org/upgrading_ruby_on_rails.html in December 2026. When you can reach the web, check that guide and the target's release notes (https://guides.rubyonrails.org/<major>_<minor>_release_notes.html) for anything newer, and say which you used.
- The app's own deprecation warnings on its current version beat any list: run the suite and read them (see the `deprecation-sweep` skill).
