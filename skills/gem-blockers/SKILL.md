---
name: gem-blockers
description: Find the gems in a Rails app's Gemfile.lock that block moving to a given Rails version, and what to do about each one (upgrade, replace or remove). Use when the user asks which gems block a Rails upgrade, whether a gem supports Rails X, or why bundle update rails fails.
argument-hint: "[target Rails version, e.g. 7.2]"
---

# Gems that block a Rails version

## 1. Run the lockfile check

From the app's root, run this with Ruby, passing the lockfile and the target version (leave the version out for the next one). It needs only Ruby's standard library, not the app's bundle, and makes no network calls:

```bash
ruby - Gemfile.lock 7.2 <<'RUBY'
require "rubygems"

RAILS_COMPONENTS = %w[
  rails railties activerecord activesupport actionpack actionview activemodel
  activejob actionmailer actioncable activestorage actiontext actionmailbox
].freeze

lock_path = ARGV[0] || "Gemfile.lock"
abort "No lockfile at #{lock_path}" unless File.exist?(lock_path)

specs = {}     # name => version string
deps = {}      # name => [[dep_name, [requirement strings]]]
ruby_version = nil
bundled_with = nil
section = nil
current = nil

File.foreach(lock_path) do |line|
  line = line.chomp
  if line =~ /\A[A-Z]/
    section = line.strip
    next
  end

  case section
  when "GEM", "GIT", "PATH"
    if (m = line.match(/\A {4}([^\s(]+) \(([^)]+)\)\z/))
      # gem line, e.g. "    devise (4.9.3)" or "    nokogiri (1.16.0-arm64-darwin)"
      name = m[1]
      version = m[2].split("-").first
      specs[name] = version
      deps[name] ||= []
      current = name
    elsif (m = line.match(/\A {6}([^\s(]+)(?: \(([^)]+)\))?\z/)) && current
      reqs = m[2] ? m[2].split(",").map(&:strip) : []
      deps[current] << [m[1], reqs]
    end
  when "RUBY VERSION"
    ruby_version ||= line.strip unless line.strip.empty?
  when "BUNDLED WITH"
    bundled_with ||= line.strip unless line.strip.empty?
  end
end

current_rails = specs["rails"] || specs["railties"]

target = ARGV[1]
if target.nil?
  abort "No rails or railties in #{lock_path}; pass a target version." unless current_rails
  seg = Gem::Version.new(current_rails).segments
  # Last minor version of each major, where the next hop is a new major.
  last_minor = { 4 => 2, 5 => 2, 6 => 1, 7 => 2 }
  target = if last_minor[seg[0]] && seg[1].to_i >= last_minor[seg[0]]
             "#{seg[0] + 1}.0.0"
           else
             "#{seg[0]}.#{seg[1].to_i + 1}.0"
           end
end
target = "#{target}.0" if target.count(".") == 1
target_version = Gem::Version.new(target)

puts "Lockfile:       #{lock_path}"
puts "Current Rails:  #{current_rails || 'not found'}"
puts "Target Rails:   #{target_version}"
puts "Ruby (locked):  #{ruby_version || 'not recorded'}"
puts "Bundler:        #{bundled_with || 'not recorded'}"
puts

blockers = []
deps.each do |name, list|
  next if RAILS_COMPONENTS.include?(name)

  list.each do |dep_name, reqs|
    next unless RAILS_COMPONENTS.include?(dep_name)
    next if reqs.empty?

    requirement = Gem::Requirement.new(*reqs)
    next if requirement.satisfied_by?(target_version)

    blockers << [name, specs[name], dep_name, reqs.join(", ")]
  end
end

if blockers.empty?
  puts "No locked gem rejects Rails #{target_version} through a Rails dependency."
  puts "Still check git/path gems, gems that patch Rails without depending on it, and Ruby requirements."
else
  blockers.uniq! { |b| b[0] }
  width = [blockers.map { |b| b[0].length }.max, 3].max
  puts "#{blockers.size} gem(s) block Rails #{target_version} at their locked version:"
  puts
  puts "#{'Gem'.ljust(width)}  #{'Locked'.ljust(12)}  Requirement"
  blockers.sort.each do |name, version, dep_name, reqs|
    puts "#{name.ljust(width)}  #{version.to_s.ljust(12)}  #{dep_name} #{reqs}"
  end
  puts
  puts "A newer release of each may allow it: check rubygems.org before planning a replacement."
end
RUBY
```

It reads the lockfile and lists every locked gem whose dependency on a Rails component (`rails`, `railties`, `activerecord`, `activesupport`, `actionpack`, `actionview`, `activemodel`, `activejob`, `actionmailer`, `actioncable`, `activestorage`, `actiontext`, `actionmailbox`) does not allow the target. It also prints the `RUBY VERSION` and `BUNDLED WITH` lines. With no target it picks the next release: the next minor version, or the next major after 4.2, 5.2, 6.1 and 7.2.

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
