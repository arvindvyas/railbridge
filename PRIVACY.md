# RailBridge privacy policy

Last updated: 15 December 2026

RailBridge is a set of instructions (skills) for Claude Code. It has no server, no account, no MCP connector, no hooks and no analytics. The author receives no data from it.

## What happens on your machine

When you use RailBridge, Claude Code reads files in the project you have open (such as `Gemfile.lock`, `config/` and your code), may run commands you approve (your test suite, `bin/rails zeitwerk:check`, a Ruby check of `Gemfile.lock`), and writes `UPGRADE_PLAN.md` and `tmp/deprecations.log` in your project. Nothing is stored anywhere else by RailBridge.

## What is sent over the network

Only when Claude's web tools are available, RailBridge asks Claude to read public pages:

- `guides.rubyonrails.org`: the Rails upgrade guide and release notes.
- `rubygems.org`: versions and dependencies of the gems in your lockfile. The names of those gems are sent in the request.
- Public GitHub pages and changelogs of those gems.

No source code, credentials or personal data from your project is sent by RailBridge. Your conversation with Claude is handled under Anthropic's own terms and privacy policy.

## Children

RailBridge is a developer tool and is not intended for people under 18.

## Contact

Questions or concerns: open an issue at https://github.com/arvindvyas/railbridge/issues
