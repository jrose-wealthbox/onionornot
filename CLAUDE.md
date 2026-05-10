# Onion Or Not

Rails 8.1 game where players guess if a headline is from The Onion or a real news source.

## Development

- `bin/dev` to start (runs server + Tailwind watcher)
- `bin/rails test` to run unit/integration tests (minitest)
- `bin/rails test:system` for system tests (Capybara + Selenium)
- `bin/rails headlines:fetch` to populate headlines from RSS feeds
- SQLite database

## Architecture

- Headlines fetched via `lib/headline_fetcher/` sources (Onion, UPI, Sky News, UNILAD, Mirror)
- Games have 7 rounds, each with a Guess tied to a Headline
- Weighted headline selection based on fool_rate (how often a headline fools players)
- Admin namespace at `/admin` for browsing games/headlines (no auth yet)
- Tailwind CSS, Hotwire (Turbo + Stimulus), importmap

## Testing

- Minitest with fixtures
- System tests use Capybara with Selenium WebDriver
- Run specific test file: `bin/rails test test/models/game_test.rb`

## Style

- rubocop-rails-omakase for Ruby style
- Run `bundle exec rubocop` to check, `bundle exec rubocop -a` to autocorrect
