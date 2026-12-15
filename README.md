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

## Install

Test locally:

```bash
claude --plugin-dir path/to/railbridge
```

## License

MIT
