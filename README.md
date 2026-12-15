# RailBridge

RailBridge helps Claude Code upgrade Ruby on Rails apps safely, one minor version at a time. It reads your app (Gemfile.lock, config, autoloader, deprecation warnings, monkey patches) and turns that into a concrete plan with file paths, instead of a generic checklist.

## What it does

| Skill | Use it for |
|---|---|
| `/railbridge:upgrade-plan [version]` | Writes `UPGRADE_PLAN.md`: hops, blocking gems, code changes, framework defaults and risks for your app. |
| `gem-blockers` | "Which gems block Rails 7.2?" Checks every locked gem's Rails dependency against the target and finds the fix (upgrade, replace, remove). |
| `deprecation-sweep` | Runs your suite, groups `DEPRECATION WARNING`s, and fixes the ones in your code on your current version. |
| `rails-upgrade-knowledge` | What changes at each hop from Rails 5.2 to 8.1, with Ruby minimums and what to search for. |

Skills load on their own when you ask about a Rails upgrade; you can also call them by name.

## Examples

```
/railbridge:upgrade-plan 8.0
Which gems block the next Rails version?
Fix the deprecation warnings in the models before we move to 7.2
What breaks going from 7.0 to 7.1?
```

## Requirements

- A Rails app with a `Gemfile.lock`.
- Ruby on your PATH, for the gem check (it uses only the standard library, so the app's bundle does not need to install).
- A test suite helps a lot: the plan and the deprecation sweep use it.

RailBridge does not change your Gemfile or code unless you ask. Plans say which sources were checked; the version notes come from the official Rails upgrade guide.

## What it runs, reads, writes and fetches

RailBridge has no MCP server, no hooks and no telemetry. It sends nothing to the author, and stores no data of its own.

- **Reads** files in your project: `Gemfile`, `Gemfile.lock`, `config/`, `app/`, `lib/`, test files and `log/*.log`.
- **Runs** on your machine, through Claude Code's normal permission prompts: a short Ruby snippet written out in the gem-blockers skill (reads only `Gemfile.lock`, standard library only, no network), your test suite (`bin/rails test` or `bundle exec rspec`), `bin/rails zeitwerk:check`, and `gem list --remote` when checking newer gem versions.
- **Writes** `UPGRADE_PLAN.md` in your project root and, during a deprecation sweep, `tmp/deprecations.log`. It edits code only when you ask for fixes.
- **Fetches** public pages only, with Claude's own web tools, when they are available: `guides.rubyonrails.org` (upgrade guide and release notes), `rubygems.org` (gem versions and dependencies, so the names of your gems are sent there), and the public GitHub pages or changelogs of the gems in your lockfile. Nothing from your code is sent.

## Install

Test locally:

```bash
claude --plugin-dir path/to/railbridge
```

## License

MIT
