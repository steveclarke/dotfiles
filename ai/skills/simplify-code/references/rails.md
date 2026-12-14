# Rails: what gets hand-rolled

Check the Rails version in `Gemfile.lock` first.

- `normalizes` (7.1+) instead of a `before_validation` that strips or downcases
- `enum` instead of a constant list plus `validates inclusion:`
- `has_secure_token` or `generates_token_for` (7.1+) instead of `SecureRandom` in a callback
- `params.expect` (8.0+), where the app uses it, instead of `require(...).permit(...)`
- `rescue_from` in a base controller instead of the same `rescue` in each action
- `includes` or `preload` instead of a query per row; a preloaded association read, not queried again through a scope
- `find_each`, `insert_all` and `perform_all_later` instead of loops that load or enqueue one at a time
- `delegate`, `store_accessor`, `counter_cache`, `touch:` and `dependent:` instead of hand-written versions
- Number and date helpers, and Ruby's `CSV`, instead of hand-built formatting and quoting
- A service object, concern or factory with one caller that only wraps a model call
- Dead code: actions with no route (`bin/rails routes`), scopes and methods with no caller (grep; `debride` if installed), jobs never enqueued
