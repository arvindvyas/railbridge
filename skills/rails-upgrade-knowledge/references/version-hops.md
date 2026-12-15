# Rails version hops: what changes

Source: the official Rails upgrade guide (Upgrading Ruby on Rails, on the Rails Guides site), checked 2026-12, plus each version's release notes.

## Every hop

1. Tests green on the current version.
2. Move to the latest **patch** of the current minor version and fix its deprecations.
3. Change `rails` in the app's gem list to the next minor version and update the Rails gems.
4. Move the Rails JavaScript libraries the app lists to the same Rails version, and refresh the jsbundling-rails setup if the app uses it.
5. Run the Rails update task: review every conflict, keep the app's own changes. It creates `config/initializers/new_framework_defaults_X_Y.rb`.
6. Tests green, deploy. Then turn on the new defaults one at a time (over several deploys if needed), delete that file and raise `config.load_defaults`.

## Ruby minimums

| Rails | Ruby |
|---|---|
| 8.0, 8.1 | 3.2.0+ |
| 7.2 | 3.1.0+ |
| 7.0, 7.1 | 2.7.0+ |
| 6.0, 6.1 | 2.5.0+ |

Upgrade Ruby as its own step, before Rails.

## 5.2 → 6.0

| Change | Search the app for |
|---|---|
| Zeitwerk autoloader becomes the default (classic still allowed, deprecated). One file one constant, `require_dependency` not needed, concerns and `app/*` subfolders as namespaces. | `config.autoloader`, `require_dependency`, files defining more than one top-level constant; Rails' Zeitwerk check task |
| `config.hosts` (host authorization) in development | development requests from other hostnames (tunnels, container host names) |
| Signed/encrypted cookies embed purpose and expiry; old cookies still read. Rolling back after `load_defaults 6.0` breaks new cookies. | `cookies.signed`, `cookies.encrypted` |
| Rails JavaScript libraries (UJS, Action Cable, Active Storage) moved under a new rails namespace with new names | old names `rails-ujs`, `actioncable`, `activestorage` in the app's JavaScript library list and JS imports |
| Action Cable JS API changes | `ActionCable.WebSocket`, `ActionCable.logger` overrides |
| `ActionDispatch::Response#content_type` returns the header unchanged (with charset) | `response.content_type ==` in tests and code |
| Active Storage: assigning to `has_many_attached` replaces instead of appends | `.images =`, `.attachments =`, `update(images: ...)` on `has_many_attached` |
| Webpacker is the new-app default for JS (existing apps keep Sprockets) | — |
| `update_attributes` deprecated (removed in 6.1) | `update_attributes` |

## 6.0 → 6.1

| Change | Search the app for |
|---|---|
| `config_for` return value: no String-key access | `config_for(` then `["..."]` |
| `respond_to#any` content type follows the requested format | `format.any` |
| `halted_callback_hook` gets a second argument | `def halted_callback_hook` |
| Controller `helper` uses `String#constantize` | `helper "` with strings |
| HTTP→HTTPS redirect uses 308 | `force_ssl` tests that expect 301 |
| Active Storage variants need `image_processing` gem | `variant(` without `image_processing` in gem list |
| `ActiveModel::Error` objects; appending to `errors[:x]`, assigning to `errors.messages[...]` etc. deprecated (removed in 7.0) | appends to `errors[...]`, `errors.messages`, `errors.details`, `errors.keys`, `errors.values`, `errors.to_h` |
| `where.not` with several conditions changes from NOR to NAND | `where.not(` with a hash of 2+ keys |
| Classic autoloader deprecated | `config.autoloader = :classic` |

## 6.1 → 7.0

| Change | Search the app for |
|---|---|
| **Zeitwerk only.** Classic autoloader removed; `config.autoloader=` deleted; `ActiveSupport::Dependencies` private API deleted | `config.autoloader`, `ActiveSupport::Dependencies.` |
| No autoloading of reloadable constants during initialization | initializers referencing `app/` constants directly; wrap in `Rails.application.config.to_prepare` |
| `button_to` with a persisted record sends PATCH | `button_to` with an Active Record object or array in the URL |
| Spring must be ≥ 3.0.0; `config.cache_classes = false` in test | `spring` in the app's lockfile |
| `rails` no longer depends on `sprockets-rails`; an app that still uses Sprockets must list it itself | `app/assets/config/manifest.js`, `sprockets` |
| `ActionDispatch::Request#content_type` returns the header unchanged | `request.content_type` |
| Key generator digest SHA1 → SHA256: needs a cookie rotator to keep existing cookies valid | `config.active_support.key_generator_hash_digest_class` |
| `ActiveSupport::Digest` SHA256 by default (changes ETags and cache keys) | `ActiveSupport::Digest` |
| New cache serialization format 7.0 (rolling deploys: change it in a later deploy) | `cache_format_version` |
| Active Storage default variant processor `:vips` (MiniMagick option names differ: `resize` → `resize_to_limit`, crop array, `monochrome` → `colourspace`) | `variant(`, `variant_processor` |
| Rails version in schema dump `ActiveRecord::Schema[7.0]` | `db/schema.rb` |
| `to_s(:format)` on dates/numbers deprecated → `to_fs(:format)` (removed in 7.1) | `\.to_s\(:` |
| Webpacker retired; new apps use importmap / jsbundling / cssbundling | `webpacker` in gem list |

## 7.0 → 7.1

| Change | Search the app for |
|---|---|
| Dev/test secret moves from `tmp/development_secret.txt` to `tmp/local_secret.txt` | rename the file to keep sessions |
| New cache format 7.1 (rolling deploy: switch after first deploy) | `cache_format_version` |
| Autoloaded paths no longer in Ruby's load path (`lib` still is) | `require "` of files under `app/` |
| `config.autoload_lib(ignore: %w[assets tasks])` replaces manual `lib` autoload setup | `autoload_paths`, `eager_load_paths` with `lib` |
| `ActiveStorage::BaseController` no longer includes streaming | controllers subclassing it that call `send_blob_stream` |
| `MemCacheStore`/`RedisCacheStore` use connection pooling by default | `pool:` options, `connection_pool` gem |
| SQLite strict strings mode | double-quoted string literals in SQL on SQLite |
| Mailer previews: `preview_paths` (plural) | `preview_path` |
| `raise_on_missing_translations = true` raises everywhere, not just views | that setting |
| The Rails test command now runs the `test:prepare` task first | CI scripts that build assets before tests |
| Rails UJS import syntax changed | the default import of Rails UJS in JS files |
| `Rails.logger` is a `BroadcastLogger`; `ActiveSupport::Logger.broadcast` removed | `Logger.broadcast`, `Rails.logger.extend` |
| Active Record Encryption: SHA256 default digest (keep SHA1 to read old data) | `encrypts`, `active_record.encryption` config |
| New exception handling in controller/integration/system tests (`action_dispatch.show_exceptions` takes `:all`, `:rescuable`, `:none`) | `show_exceptions = true/false` |
| `Rails.application.secrets` deprecated (removed in 7.2); move the values to Rails' encrypted configuration | `Rails.application.secrets` |
| `serialize` needs `coder:` / `type:` keywords | `serialize :` with a positional class |

## 7.1 → 7.2

| Change | Search the app for |
|---|---|
| Ruby 3.1+ | `.ruby-version` |
| All tests respect `config.active_job.queue_adapter` | `queue_adapter` in `config/application.rb` or `environments/test.rb` while tests rely on `TestAdapter` helpers |
| `alias_attribute` bypasses custom methods on the original attribute (deprecated in 7.1) | `alias_attribute` where the original attribute has a custom reader |
| `Rails.application.secrets` removed | `secrets.` |
| `ActiveRecord::Base.connection` soft-deprecated → `with_connection` / `lease_connection` | `.connection.` in app code |
| YJIT on by default (Ruby 3.3+) | memory-tight containers |
| New-app defaults: `allow_browser`, dev containers, Brakeman/RuboCop in CI | — |

## 7.2 → 8.0

| Change | Search the app for |
|---|---|
| Ruby 3.2+ | `.ruby-version` |
| Things deprecated in 7.2 are removed: run 7.2 with deprecations visible first | `DEPRECATION WARNING` |
| New-app defaults (existing apps not forced): Propshaft instead of Sprockets, Solid Cache / Queue / Cable, Kamal 2, Thruster, authentication generator | — |
| `params.expect` added as the safer form of `params.require(...).permit(...)` | optional cleanup |

Read the "Removals" sections of the Rails 8.0 release notes for the exact list.

## 8.0 → 8.1

| Change | Search the app for |
|---|---|
| `schema.rb` columns sorted alphabetically: one noisy diff, no behaviour change. Use `structure.sql` to keep column order. | `db/schema.rb` |
| Ruby 3.2+ (same as 8.0) | — |

Read the "Removals" and "Deprecations" sections of the Rails 8.1 release notes for the rest.
