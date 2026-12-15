# RailBridge privacy policy

Last updated: 15 December 2026

RailBridge is a set of instructions (skills) for Claude Code. It has no server, no account, no connector and no analytics. The author receives no data from it.

## What happens on your machine

When you use RailBridge, Claude Code reads files in the project you have open (such as the app's lockfile, `config/` and your code), may run your test suite and Rails' own check and update tasks after asking you, and writes `UPGRADE_PLAN.md` and a deprecation log under `tmp/` in your project. RailBridge stores nothing anywhere else.

## What is sent over the network

Only when Claude's web tools are available, RailBridge asks Claude to read public pages:

- The Rails Guides site: the Rails upgrade guide and release notes.
- The public Ruby gem index: versions and dependencies of the gems in your lockfile. The names of those gems are sent in the request.
- Public source pages and changelogs of those gems.

No source code, secrets or personal data from your project is sent by RailBridge. Your conversation with Claude is handled under Anthropic's own terms and privacy policy.

## Children

RailBridge is a developer tool and is not intended for people under 18.

## Contact

Questions or concerns: open an issue in the RailBridge repository on GitHub (linked from the listing).
