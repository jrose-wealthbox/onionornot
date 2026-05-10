# Onion Or Not - Project Overview

## Purpose
"Onion Or Not" is a web-based quiz game where players try to distinguish real news headlines from satirical ones (from The Onion). Players are shown 7 headlines per game and guess whether each is from The Onion or a real news source.

## Tech Stack
- **Framework:** Ruby on Rails 8.1.3
- **Ruby version:** 4.0.1
- **Database:** SQLite3
- **Frontend:** Hotwire (Turbo + Stimulus), Tailwind CSS, Import Maps
- **Asset pipeline:** Propshaft
- **Background jobs:** Solid Queue
- **Caching:** Solid Cache
- **WebSockets:** Solid Cable
- **Deployment:** Kamal (Docker-based)
- **Testing:** Minitest (Rails default), Capybara + Selenium for system tests

## Domain Model
- **Game** — A session of 7 rounds, identified by cookie_token. Tracks score and completion.
- **Headline** — A news headline fetched from RSS feeds. Sources: theonion, upi, skynews, unilad, mirror. Has weighted selection based on fool_rate.
- **Guess** — Links a game to a headline at a position. Records whether the player guessed "onion" and whether they were correct.

## Key Features
- Headlines fetched from RSS feeds via `HeadlineFetcher` (lib/headline_fetcher/)
- Weighted headline selection favoring headlines with higher fool rates
- Title case normalization for display
- Admin interface for browsing games and headlines, toggling headline active status
- Active Storage for headline thumbnails

## Routes
- `GET /` → new game
- `POST /games` → create game
- `GET /games/:id` → play game (show current headline)
- `POST /games/:id/guesses` → submit guess
- `GET /games/:id/summary` → game results
- `GET /admin` → admin games list
- `GET /admin/headlines` → admin headlines list
- `PATCH /admin/headlines/:id/toggle_active` → toggle headline