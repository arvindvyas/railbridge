---
name: upgrade-plan
description: Write UPGRADE_PLAN.md for the Rails app in the current folder, a step-by-step plan to move it to a newer Rails version one minor version at a time. Use when the user asks to plan, scope or estimate a Rails upgrade, asks "how hard is it to upgrade to Rails X", or runs /railbridge:upgrade-plan.
argument-hint: "[target Rails version, e.g. 8.0]"
---

# Rails upgrade plan

Produce `UPGRADE_PLAN.md` in the app's root: a plan a team can follow, grounded in this app's own code, not a generic checklist.

The target is the Rails version the user gave. If they gave none, plan to the next minor version after the current one, and list the later hops to the latest stable release in a short "After this" section.

## 1. Read the app (do not change anything yet)

Collect facts, and keep the file and line for every claim the plan makes.

- **Versions**: Rails and Ruby from the app's lockfile (`rails (x.y.z)`, `RUBY VERSION`), `.ruby-version`, `.tool-versions`, `Dockerfile`, CI config. Note mismatches.
- **Defaults**: `config.load_defaults` in `config/application.rb`, and whether `config/initializers/new_framework_defaults*.rb` exists (a half-finished earlier upgrade).
- **Autoloader**: `config.autoloader = :classic` or no Zeitwerk means Rails 7.0+ is blocked until it moves to Zeitwerk. When the app can boot, run Rails' Zeitwerk check task.
- **Gems**: follow the `gem-blockers` skill in this plugin for the target version, or read the app's lockfile for gems that pin `rails`, `railties`, `activerecord`, `activesupport`, `actionpack` or `activemodel`.
- **Frontend**: Sprockets, Webpacker, jsbundling, importmap, Propshaft, Vite.
- **Tests**: what runs (`spec/` or `test/`), how big it is, whether CI is green. Without a passing suite the first phase is getting one.
- **Deprecations**: search `log/test.log` and recent CI output for `DEPRECATION WARNING`, and count them by message.
- **Monkey patches**: `config/initializers/*` and `lib/` files that reopen Rails classes (`class ActiveRecord::Base`, `module ActionController`, `prepend`, `alias_method`). These break silently across versions.
- **Database**: adapter and version in `config/database.yml`; check them against the target's minimums.

Read `references/version-hops.md` in the `rails-upgrade-knowledge` skill of this plugin for what changes at each hop. Where you can reach the web, confirm against the official Rails upgrade guide (Upgrading Ruby on Rails, on the Rails Guides site) and the release notes for the target. Say in the plan which sources you checked.

## 2. Plan rules

- **One minor version per hop** (7.0 → 7.1 → 7.2 → 8.0). Never skip one: each hop's deprecations are the next hop's errors.
- **Ruby before Rails** when the target needs a newer Ruby, as its own phase with its own deploy.
- **Each hop ships to production on its own** before the next one starts.
- **`load_defaults` is a separate step** from the gem bump: first bump Rails with the old defaults, then turn on the new framework defaults one by one using `new_framework_defaults_X_Y.rb`, then raise `load_defaults`.
- Fix deprecations on the **current** version first, while they are warnings.
- Prefer upgrading or replacing a blocking gem over forking it. Fork only when there is nothing else, and say so.

## 3. Write UPGRADE_PLAN.md

Use this structure. Keep it specific: name files, gems and counts from this app.

```markdown
# Rails upgrade plan: <current> → <target>

## Summary
Current: Rails x.y.z on Ruby a.b.c, load_defaults x.y. Target: ...
Hops: x.y → ... Effort: S / M / L per hop, and the one or two things that drive it.

## Before the first hop
- [ ] Test suite green on CI (state today: ...)
- [ ] Deprecation warnings visible in test and development
- [ ] Ruby upgrade if needed (from → to, why)

## Hop 1: Rails x.y → x.z
### Blocking gems
| Gem | Locked | Needs | Action |
### Code changes
- [ ] <change> — `path/file.rb:line` — why (link to guide section)
### Framework defaults
- [ ] run the Rails update task, review each diff, keep this app's changes
- [ ] turn on the new framework defaults one at a time: <list the ones that affect this app>
### Done when
- [ ] suite green, no new deprecations, deployed, load_defaults x.z

## Hop 2 ...

## Risks
Monkey patches, abandoned gems, untested areas, with file paths.

## Sources
What was read: files in this app, and the guides/changelogs checked (with URLs), or "offline: guide not checked".
```

## 4. Finish

Tell the user the hop count, the biggest blocker, and anything you could not check (for example, the app would not boot, or no web access). Do not start changing the app's gem list or code unless they ask.
