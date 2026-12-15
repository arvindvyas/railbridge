#!/usr/bin/env ruby
# frozen_string_literal: true

# Lists gems in a Gemfile.lock whose dependency on a Rails component
# does not allow a target Rails version.
#
# Usage: ruby gem_blockers.rb [path/to/Gemfile.lock] [target_version]
# Uses only the Ruby standard library (rubygems), so it runs without the app's bundle.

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
