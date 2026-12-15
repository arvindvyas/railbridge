# RailBridge

RailBridge helps Claude plan and carry out Ruby on Rails upgrades safely, one minor version at a time. It reads your app (its locked gem versions, config, autoloader, deprecation warnings and monkey patches) and turns that into a concrete plan with file paths, instead of a generic checklist.

## What it does

| Skill | Use it for |
|---|---|
| upgrade-plan | Writes `UPGRADE_PLAN.md` for your app: the hops, blocking gems, code changes, framework defaults and risks. |
| gem-blockers | Finds the gems that block the next Rails version and the fix for each one: a newer release, a replacement, or removal. |
| deprecation-sweep | Groups the deprecation warnings your tests print and fixes the ones in your own code while you are still on your current version. |
| rails-upgrade-knowledge | What changes at each hop from Rails 5.2 to 8.1, with the Ruby minimums and what to search for in your app. |

Claude picks the right skill when you ask about a Rails upgrade.

## Examples

Ask Claude, in a Rails app:

- "Plan our upgrade to Rails 8.0"
- "Which gems block the next Rails version?"
- "Fix the deprecation warnings in the models before we move to 7.2"
- "What breaks going from 7.0 to 7.1?"

## Good to know

- Works best when the app has a test suite: the plan and the deprecation sweep use it.
- RailBridge does not change your code unless you ask. Plans say which sources were checked; the version notes come from the official Rails upgrade guide.

## Data

RailBridge is a set of instructions (skills) for Claude. It has no server, no account, no connector and no analytics. The author receives no data from it.

Claude reads files in the project you have open (such as the app's lockfile, `config/` and your code), may run your test suite and Rails' own check and update tasks after asking you, and writes `UPGRADE_PLAN.md` and a deprecation log under `tmp/` in your project.

Only when Claude's web tools are available, it reads public pages: the Rails Guides site, the public Ruby gem index (the names of your gems are sent in the request), and public source pages and changelogs of those gems. No source code, secrets or personal data from your project is sent. See PRIVACY.md for details.

## License

MIT
