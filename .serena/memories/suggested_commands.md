# Suggested Commands

## Development
- `bin/rails server` — Start the development server
- `bin/dev` — Start with Procfile.dev (Rails server + Tailwind watcher)
- `bin/rails console` — Open Rails console

## Database
- `bin/rails db:create` — Create database
- `bin/rails db:migrate` — Run pending migrations
- `bin/rails db:seed` — Seed the database
- `bin/rails db:reset` — Drop, create, migrate, seed

## Headlines
- `bin/rails headlines:fetch` — Fetch headlines from all RSS sources

## Testing
- `bin/rails test` — Run all tests
- `bin/rails test test/models/` — Run model tests
- `bin/rails test test/controllers/` — Run controller tests
- `bin/rails test:system` — Run system tests (requires browser)

## Code Quality
- `bundle exec rubocop` — Run RuboCop linter (Rails Omakase style)
- `bundle exec brakeman` — Run security scanner
- `bundle exec bundler-audit check` — Check gem vulnerabilities

## Assets
- `bin/rails tailwindcss:build` — Build Tailwind CSS
- `bin/rails tailwindcss:watch` — Watch and rebuild Tailwind CSS

## Deployment
- `kamal deploy` — Deploy via Kamal
- `kamal setup` — Initial server setup

## Utility (macOS/Darwin)
- `git log --oneline -20` — Recent commits
- `git diff` — Unstaged changes
- `open .` — Open current directory in Finder