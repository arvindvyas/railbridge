---
name: gem-blockers
description: Find the gems in a Rails app's lockfile that block moving to a given Rails version, and what to do about each one (upgrade, replace or remove). Use when the user asks which gems block a Rails upgrade, whether a gem supports Rails X, or why updating Rails fails to resolve.
argument-hint: "[target Rails version, e.g. 7.2]"
---

# Gems that block a Rails version

## 1. Pick the target

Use the version the user gave. If they gave none, take the Rails version locked in the app's lockfile (the `rails` or `railties` entry) and use the next release after it: the next minor version, except after 4.2, 5.2, 6.1 and 7.2, where the next release is the next major version (5.0, 6.0, 7.0, 8.0). Treat a target like 7.2 as 7.2.0.

## 2. Read the lockfile

Read the app's lockfile (the file next to the gem list that records exact versions) yourself. Its layout:

- Sections start at a line with no indent: `GEM`, `GIT`, `PATH`, `PLATFORMS`, `DEPENDENCIES`, `RUBY VERSION`, and a last section with the tool version that wrote the file.
- Under `specs:` in `GEM`, `GIT` and `PATH`, a line indented by **4 spaces** is a locked gem and its version, for example `devise (4.7.3)`. A platform suffix such as `nokogiri (1.15.0-arm64-darwin)` is the version 1.15.0.
- The lines indented by **6 spaces** under it are that gem's own dependencies, with their version requirements, for example `railties (>= 4.1.0, < 6.2)`. A dependency with no brackets has no requirement.

Collect, for every locked gem that is not itself part of Rails, each dependency on a Rails component: `rails`, `railties`, `activerecord`, `activesupport`, `actionpack`, `actionview`, `activemodel`, `activejob`, `actionmailer`, `actioncable`, `activestorage`, `actiontext`, `actionmailbox`.

## 3. Compare each requirement with the target

A gem blocks the target when any of its requirements on a Rails component is not met by the target version. Check every part of a requirement (they are joined by commas, and all must hold):

- `< 6.2` blocks 6.2.0 and anything higher; `<= 7.0.8` blocks 7.1.0.
- `~> 6.1` means at least 6.1 and below 7.0. `~> 6.1.4` means at least 6.1.4 and below 6.2.
- `= 6.1.7` blocks every other version.
- `>= 4.1.0` never blocks an upgrade.

Compare versions segment by segment as numbers: 7.10 is higher than 7.9.

Also note the `RUBY VERSION` line, and check the Ruby version against the target's minimum (see the `rails-upgrade-knowledge` skill in this plugin).

The lockfile shows only the **locked** versions. A gem that blocks the target there may already have a newer release that works.

## 4. For each blocked gem, find the fix

In order, stop at the first that answers it:

1. **Newer release**: look up the gem's published versions on the public Ruby gem index, and the dependencies of the newest ones. Note the lowest version that allows the target, and whether it also needs a newer Ruby.
2. **Project status**: the gem's changelog or source repository: last release date, open issues about the target Rails version, an archived repository.
3. **Replacement**: when the gem is abandoned, name the usual replacement and what moving costs (for example, `paperclip` → Active Storage, `webpacker` → `jsbundling-rails` or `shakapacker`, `sass-rails` → `dartsass-rails` or `cssbundling-rails`).
4. **Remove**: whether the app still uses it: search `app/`, `lib/` and `config/` for its constants and helpers.

Also check what the lockfile cannot tell you:
- gems from `GIT` or `PATH` sections, and forks;
- gems with **no** Rails dependency that patch Rails internals (look in their source for code that reopens `ActiveRecord` or `ActionController` classes);
- gems whose required Ruby version excludes the Ruby that the target Rails needs.

## 5. Report

Start with the target, the locked Rails and Ruby versions, and how many gems block. Then a table, worst first:

| Gem | Locked | Requirement | Fix | Effort |
|---|---|---|---|---|
| devise | 4.7.3 | railties < 6.2 | move to 4.9.0 or later | S |

Then the order to do them in (gems that unblock others first), and anything you could not check without the web. Do not edit the app's gem list unless asked.
