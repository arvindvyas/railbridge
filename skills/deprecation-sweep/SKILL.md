---
name: deprecation-sweep
description: Find the Rails deprecation warnings an app produces and fix them on its current Rails version, before an upgrade turns them into errors. Use when the user asks to fix deprecation warnings, clean up before a Rails upgrade, or asks what DEPRECATION WARNING lines in their logs mean.
---

# Rails deprecation sweep

Fix deprecations while the app is still on its current version, where they are only warnings. Small commits, tests green after each.

## 1. Collect the warnings

Prefer real output over guessing from code:

1. Make sure warnings are shown: in `config/environments/test.rb`, `config.active_support.deprecation = :stderr` (or `:log`). Do not switch to `:raise` without asking; it can turn a green suite red at once.
2. Run the app's test suite (Minitest or RSpec, whichever the app uses), or the part the user names, and keep its full output, including warnings, in a log file under `tmp/` so it can be grouped.
3. Also read `log/test.log` and `log/development.log` if present.
4. Group by message (strip the "called from" part) and count. Keep one call site per group with its file and line.

If the suite cannot run, fall back to searching the code for known patterns from `references/version-hops.md` in the `rails-upgrade-knowledge` skill, and say the list is from code search, not from a run.

## 2. Sort

- **App code first**: call sites in `app/`, `lib/`, `config/`, `spec/`, `test/`.
- **Gem code**: call sites inside a gem's path. These are fixed by upgrading the gem (see the `gem-blockers` skill), not by editing the app. List them separately.
- Order groups by count, but put anything removed in the **next** Rails version first.

## 3. Fix

For each group:
- Read the warning: it usually names the replacement. Check the version's guide or changelog when it does not.
- Change every call site in the app for that group in one commit, with a message such as `Replace to_s(:db) with to_fs(:db)`.
- Run the affected tests after each group. Run the whole suite before you finish.
- Do not change behaviour beyond the deprecation. When a replacement behaves differently (for example, a new default), stop and ask.

## 4. Report

Groups fixed (with counts and commits), groups left and why (gem-owned, needs a decision, behaviour change), and the command to run to see what remains. Suggest turning on `:raise` for deprecations in test once the list is empty, so new ones fail CI.
