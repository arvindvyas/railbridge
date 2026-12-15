---
name: gem-blockers
description: Find the gems in a Rails app's Gemfile.lock that block moving to a given Rails version, and what to do about each one (upgrade, replace or remove). Use when the user asks which gems block a Rails upgrade, whether a gem supports Rails X, or why bundle update rails fails.
argument-hint: "[target Rails version, e.g. 7.2]"
---

# Gems that block a Rails version

## 1. Run the lockfile check

From the app's root, run the script in this skill's folder with the target version (default: next minor version):

```bash
ruby <this skill's folder>/scripts/gem_blockers.rb Gemfile.lock 7.2
```

It needs only Ruby and its standard library, not the app's bundle. It reads the lockfile and lists every locked gem whose dependency on a Rails component (`rails`, `railties`, `activerecord`, `activesupport`, `actionpack`, `actionview`, `activemodel`, `activejob`, `actionmailer`, `actioncable`, `activestorage`, `actiontext`, `actionmailbox`) does not allow the target. It also prints the `RUBY VERSION` and `BUNDLED WITH` lines.

It only sees the **locked** versions. A gem marked blocked may already have a newer release that works.

## 2. For each blocked gem, find the fix

In order, stop at the first that answers it:

1. **Newer release**: `gem list <name> --remote --all` or https://rubygems.org/api/v1/versions/<name>.json; then check that version's dependencies at https://rubygems.org/api/v2/rubygems/<name>/versions/<version>.json. Note the lowest version that allows the target, and whether it also needs a newer Ruby.
2. **Project status**: the gem's changelog or GitHub repository: last release date, open issues about the target Rails version, an archived repo.
3. **Replacement**: when the gem is abandoned, name the usual replacement and say what moving costs (for example, `paperclip` → Active Storage, `webpacker` → `jsbundling-rails` or `shakapacker`, `sass-rails` → `dartsass-rails` or `cssbundling-rails`).
4. **Remove**: whether the app still uses it (`grep -rn` for its constants and helpers in `app/`, `lib/`, `config/`).

Also check gems the script cannot judge:
- gems from `git:` or `path:` sources in the Gemfile, and forks;
- gems with **no** Rails dependency that patch Rails internals (search the gem's source for `ActiveRecord::`, `ActionController::` patches);
- gems whose `required_ruby_version` excludes the Ruby the target Rails needs.

## 3. Report

A table, worst first:

| Gem | Locked | Requirement | Fix | Effort |
|---|---|---|---|---|
| devise | 4.7.3 | railties < 7.0 | upgrade to ≥ 4.9.0 | S |

Then the order to do them in (gems that unblock others first), and anything you could not check offline. Do not edit the Gemfile unless asked.
