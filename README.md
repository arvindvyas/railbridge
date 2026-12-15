# RailBridge

RailBridge helps Claude Code upgrade Ruby on Rails apps safely, one minor version at a time. It reads your app (its locked gem versions, config, autoloader, deprecation warnings, monkey patches) and turns that into a concrete plan with file paths, instead of a generic checklist.

## What it does

| Skill | Use it for |
|---|---|
| `upgrade-plan` | Writes `UPGRADE_PLAN.md`: hops, blocking gems, code changes, framework defaults and risks for your app. |
| `gem-blockers` | "Which gems block Rails 7.2?" Checks every locked gem's Rails dependency against the target and finds the fix (upgrade, replace, remove). |
| `deprecation-sweep` | Runs your suite, groups `DEPRECATION WARNING`s, and fixes the ones in your code on your current version. |
| `rails-upgrade-knowledge` | What changes at each hop from Rails 5.2 to 8.1, with Ruby minimums and what to search for. |

Claude picks the right skill when you ask about a Rails upgrade; you can also ask for one by name.

## Examples

Ask Claude, in a Rails app:

- "Plan our upgrade to Rails 8.0" (or call the upgrade-plan skill as /railbridge:upgrade-plan with a version)
- "Which gems block the next Rails version?"
- "Fix the deprecation warnings in the models before we move to 7.2"
- "What breaks going from 7.0 to 7.1?"

## Requirements

- A Rails app whose gem versions are locked, as almost every Rails app has.
- A test suite helps a lot: the plan and the deprecation sweep use it.

RailBridge does not change your gem list or code unless you ask. Plans say which sources were checked; the version notes come from the official Rails upgrade guide.

## What it runs, reads, writes and fetches

RailBridge is only instructions for Claude, written as skills. It has no server and no telemetry, sends nothing to the author, and stores no data of its own.

- **Reads** files in your project: the gem list and its lockfile, `config/`, `app/`, `lib/`, test files and `log/*.log`.
- **Runs** on your machine, only when Claude Code asks you first: your test suite and Rails' own check and update tasks. The gem check is done by Claude reading the app's lockfile, with nothing extra fetched or run for it.
- **Writes** `UPGRADE_PLAN.md` in your project root and, during a deprecation sweep, `tmp/deprecations.log`. It edits code only when you ask for fixes.
- **Fetches** public pages only, with Claude's own web tools, when they are available: `guides.rubyonrails.org` (upgrade guide and release notes), the public Ruby gem index (gem versions and dependencies, so the names of your gems are sent there), and the public GitHub pages or changelogs of the gems in your lockfile. Nothing from your code is sent.

## Status

Submitted to the Claude plugin directory.

## License

MIT
