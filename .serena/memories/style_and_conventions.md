# Code Style & Conventions

## Ruby / Rails
- Uses **Rails Omakase** RuboCop style (rubocop-rails-omakase gem)
- Standard Rails conventions: RESTful routes, MVC, concerns
- No explicit type annotations (standard Ruby)
- No yard/rdoc docstrings on methods (code speaks for itself)
- Models use scopes for common queries (e.g., `scope :active`, `scope :onion`)
- Validations inline in model classes
- `private_class_method` used to hide internal class methods

## Frontend
- Hotwire (Turbo + Stimulus) for interactivity — no heavy JS framework
- Tailwind CSS for styling
- Import maps for JavaScript module loading (no webpack/esbuild)
- ERB templates

## Project Structure
- `lib/headline_fetcher/` — RSS headline fetching logic with source-specific subclasses
- `app/controllers/admin/` — Namespaced admin controllers
- `app/controllers/games/` — Namespaced game sub-resource controllers (guesses, summaries)

## Testing
- Minitest (Rails default)
- System tests with Capybara + Selenium