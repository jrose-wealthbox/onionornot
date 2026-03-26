# Onion Or Not — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a web game where users guess whether news headlines are from The Onion or real weird-news sources, with weighted selection toward headlines that fool people most.

**Architecture:** Single-controller game flow using Turbo Frames for guess/reveal transitions. Headlines fetched via rake task from RSS feeds with per-source scrapers. Active Storage for thumbnails. Cookie-based player tracking (no auth).

**Tech Stack:** Rails 8.1, SQLite, Hotwire (Turbo + Stimulus), Tailwind CSS, Propshaft, Importmap, Active Storage

**Working directory:** All paths relative to `onion-or-not/` (the Rails app root).

---

## File Structure

### Models
- `app/models/headline.rb` — Headline record with Active Storage thumbnail, fool-rate logic, weighted selection scope
- `app/models/game.rb` — Game session, headline selection algorithm, score tracking
- `app/models/guess.rb` — Individual guess within a game

### Controllers
- `app/controllers/games_controller.rb` — Landing page, start game, show current headline
- `app/controllers/games/guesses_controller.rb` — Submit a guess
- `app/controllers/games/summaries_controller.rb` — End-of-game summary
- `app/controllers/application_controller.rb` — Cookie token helper

### Views
- `app/views/layouts/application.html.erb` — Update with Tailwind
- `app/views/games/new.html.erb` — Landing page
- `app/views/games/show.html.erb` — Game page with Turbo Frame
- `app/views/games/_headline.html.erb` — Headline + guess buttons partial (Turbo Frame content)
- `app/views/games/_reveal.html.erb` — Reveal partial (replaces headline after guess)
- `app/views/games/summaries/show.html.erb` — Summary page

### Headline Fetching
- `lib/headline_fetcher.rb` — Orchestrates fetching from all sources
- `lib/headline_fetcher/base_source.rb` — Shared RSS fetch + scrape logic
- `lib/headline_fetcher/onion_source.rb` — The Onion-specific selectors
- `lib/headline_fetcher/upi_source.rb` — UPI-specific selectors
- `lib/headline_fetcher/sky_news_source.rb` — Sky News-specific selectors
- `lib/tasks/headlines.rake` — Rake task entry point

### Tests
- `test/models/headline_test.rb`
- `test/models/game_test.rb`
- `test/models/guess_test.rb`
- `test/controllers/games_controller_test.rb`
- `test/controllers/games/guesses_controller_test.rb`
- `test/controllers/games/summaries_controller_test.rb`
- `test/lib/headline_fetcher_test.rb`
- `test/system/game_flow_test.rb`
- `test/fixtures/headlines.yml`
- `test/fixtures/games.yml`
- `test/fixtures/guesses.yml`

---

## Task 1: Project Setup — Tailwind CSS and Active Storage

**Files:**
- Modify: `Gemfile`
- Modify: `app/views/layouts/application.html.erb`

- [ ] **Step 1: Install Tailwind CSS**

Add to `Gemfile`:

```ruby
gem "tailwindcss-rails"
```

Run:

```bash
cd onion-or-not && bundle install
```

Expected: Successful bundle.

- [ ] **Step 2: Run the Tailwind installer**

```bash
cd onion-or-not && bin/rails tailwindcss:install
```

Expected: Creates `config/tailwind.config.js` and `app/assets/stylesheets/application.tailwind.css`. Updates the build process.

- [ ] **Step 3: Install Active Storage**

```bash
cd onion-or-not && bin/rails active_storage:install
cd onion-or-not && bin/rails db:migrate
```

Expected: Creates Active Storage migration and runs it. Tables `active_storage_blobs`, `active_storage_attachments`, `active_storage_variant_records` exist.

- [ ] **Step 4: Verify the dev server starts**

```bash
cd onion-or-not && bin/rails server &
sleep 3
curl -s -o /dev/null -w "%{http_code}" http://localhost:3000/up
kill %1
```

Expected: HTTP 200.

- [ ] **Step 5: Commit**

```bash
cd onion-or-not && git add -A
git commit -m "Setup Tailwind CSS and Active Storage"
```

---

## Task 2: Database Schema — Headlines, Games, Guesses

**Files:**
- Create: `db/migrate/TIMESTAMP_create_headlines.rb`
- Create: `db/migrate/TIMESTAMP_create_games.rb`
- Create: `db/migrate/TIMESTAMP_create_guesses.rb`

- [ ] **Step 1: Generate the headlines migration**

```bash
cd onion-or-not && bin/rails generate migration CreateHeadlines \
  title:string source:string source_url:string summary:text \
  published_at:datetime times_shown:integer times_fooled:integer \
  rss_guid:string
```

Edit the generated migration to add defaults and indices:

```ruby
class CreateHeadlines < ActiveRecord::Migration[8.1]
  def change
    create_table :headlines do |t|
      t.string :title, null: false
      t.string :source, null: false
      t.string :source_url, null: false
      t.text :summary
      t.datetime :published_at
      t.integer :times_shown, default: 0, null: false
      t.integer :times_fooled, default: 0, null: false
      t.string :rss_guid, null: false

      t.timestamps
    end

    add_index :headlines, :rss_guid, unique: true
    add_index :headlines, :source
  end
end
```

- [ ] **Step 2: Generate the games migration**

```bash
cd onion-or-not && bin/rails generate migration CreateGames \
  cookie_token:string started_at:datetime completed_at:datetime score:integer
```

Edit the generated migration:

```ruby
class CreateGames < ActiveRecord::Migration[8.1]
  def change
    create_table :games do |t|
      t.string :cookie_token, null: false
      t.datetime :started_at, null: false
      t.datetime :completed_at
      t.integer :score, default: 0, null: false

      t.timestamps
    end

    add_index :games, :cookie_token
  end
end
```

- [ ] **Step 3: Generate the guesses migration**

```bash
cd onion-or-not && bin/rails generate migration CreateGuesses \
  game:references headline:references position:integer is_onion:boolean correct:boolean
```

Edit the generated migration:

```ruby
class CreateGuesses < ActiveRecord::Migration[8.1]
  def change
    create_table :guesses do |t|
      t.references :game, null: false, foreign_key: true
      t.references :headline, null: false, foreign_key: true
      t.integer :position, null: false
      t.boolean :is_onion, null: false
      t.boolean :correct, null: false

      t.timestamps
    end

    add_index :guesses, [:game_id, :position], unique: true
  end
end
```

- [ ] **Step 4: Run migrations**

```bash
cd onion-or-not && bin/rails db:migrate
```

Expected: All three tables created successfully.

- [ ] **Step 5: Verify schema**

```bash
cd onion-or-not && bin/rails db:schema:dump
```

Check `db/schema.rb` contains `headlines`, `games`, `guesses` tables with correct columns.

- [ ] **Step 6: Commit**

```bash
cd onion-or-not && git add -A
git commit -m "Add database schema for headlines, games, and guesses"
```

---

## Task 3: Models — Headline, Game, Guess

**Files:**
- Create: `app/models/headline.rb`
- Create: `app/models/game.rb`
- Create: `app/models/guess.rb`
- Create: `test/models/headline_test.rb`
- Create: `test/models/game_test.rb`
- Create: `test/models/guess_test.rb`
- Create: `test/fixtures/headlines.yml`
- Create: `test/fixtures/games.yml`
- Create: `test/fixtures/guesses.yml`

- [ ] **Step 1: Write fixtures**

`test/fixtures/headlines.yml`:

```yaml
onion_headline:
  title: "Nation's Dog Owners Confirm TSA-Approved Carrying Cases Approach Cat-Carrier Levels Of Indignity"
  source: "theonion"
  source_url: "https://theonion.com/example-onion-article"
  summary: "A satirical take on pet travel."
  published_at: <%= 2.days.ago.to_fs(:db) %>
  times_shown: 10
  times_fooled: 7
  rss_guid: "onion-guid-001"

real_headline:
  title: "Florida Man Arrested For Throwing Alligator Through Drive-Thru Window"
  source: "upi"
  source_url: "https://www.upi.com/example-upi-article"
  summary: "A real news story about an unusual incident."
  published_at: <%= 1.day.ago.to_fs(:db) %>
  times_shown: 10
  times_fooled: 3
  rss_guid: "upi-guid-001"

fresh_headline:
  title: "Cat Elected Mayor Of Small Town For Third Consecutive Term"
  source: "skynews"
  source_url: "https://news.sky.com/example-sky-article"
  summary: "A small town continues its tradition."
  published_at: <%= 3.hours.ago.to_fs(:db) %>
  times_shown: 0
  times_fooled: 0
  rss_guid: "sky-guid-001"

<% (1..7).each do |i| %>
extra_headline_<%= i %>:
  title: "Extra Headline Number <%= i %>"
  source: <%= i.odd? ? '"theonion"' : '"upi"' %>
  source_url: "https://example.com/article-<%= i %>"
  summary: "Summary for extra headline <%= i %>."
  published_at: <%= i.days.ago.to_fs(:db) %>
  times_shown: 5
  times_fooled: 2
  rss_guid: "extra-guid-<%= i %>"
<% end %>
```

`test/fixtures/games.yml`:

```yaml
active_game:
  cookie_token: "test-token-abc"
  started_at: <%= 5.minutes.ago.to_fs(:db) %>
  completed_at:
  score: 0

completed_game:
  cookie_token: "test-token-abc"
  started_at: <%= 1.hour.ago.to_fs(:db) %>
  completed_at: <%= 50.minutes.ago.to_fs(:db) %>
  score: 5
```

`test/fixtures/guesses.yml`:

```yaml
completed_guess_one:
  game: completed_game
  headline: onion_headline
  position: 1
  is_onion: true
  correct: true
```

- [ ] **Step 2: Write Headline model tests**

`test/models/headline_test.rb`:

```ruby
require "test_helper"

class HeadlineTest < ActiveSupport::TestCase
  test "onion? returns true for theonion source" do
    headline = headlines(:onion_headline)
    assert headline.onion?
  end

  test "onion? returns false for non-onion source" do
    headline = headlines(:real_headline)
    assert_not headline.onion?
  end

  test "fool_rate returns times_fooled / times_shown" do
    headline = headlines(:onion_headline)
    assert_in_delta 0.7, headline.fool_rate, 0.01
  end

  test "fool_rate returns 0.5 for never-shown headlines" do
    headline = headlines(:fresh_headline)
    assert_in_delta 0.5, headline.fool_rate, 0.01
  end

  test "weighted_selection returns requested number of headlines" do
    selected = Headline.weighted_selection(count: 7, exclude_ids: [])
    assert_equal 7, selected.size
  end

  test "weighted_selection excludes specified headline ids" do
    excluded = [headlines(:onion_headline).id, headlines(:real_headline).id]
    selected = Headline.weighted_selection(count: 7, exclude_ids: excluded)
    selected_ids = selected.map(&:id)
    excluded.each do |id|
      assert_not_includes selected_ids, id
    end
  end

  test "weighted_selection backfills when not enough unseen headlines" do
    all_ids = Headline.pluck(:id)
    exclude_all_but_three = all_ids[0..6]
    selected = Headline.weighted_selection(count: 7, exclude_ids: exclude_all_but_three)
    assert_equal 7, selected.size
  end
end
```

- [ ] **Step 3: Run tests to verify they fail**

```bash
cd onion-or-not && bin/rails test test/models/headline_test.rb
```

Expected: Failures because model methods don't exist yet.

- [ ] **Step 4: Implement Headline model**

`app/models/headline.rb`:

```ruby
class Headline < ApplicationRecord
  has_one_attached :thumbnail

  has_many :guesses, dependent: :restrict_with_exception

  validates :title, :source, :source_url, :rss_guid, presence: true
  validates :rss_guid, uniqueness: true
  validates :source, inclusion: { in: %w[theonion upi skynews] }

  scope :onion, -> { where(source: "theonion") }
  scope :real, -> { where.not(source: "theonion") }

  def onion?
    source == "theonion"
  end

  def fool_rate
    return 0.5 if times_shown.zero?
    times_fooled.to_f / times_shown
  end

  def self.weighted_selection(count:, exclude_ids:)
    pool = where.not(id: exclude_ids).to_a

    if pool.size < count
      backfill_ids = where(id: exclude_ids)
        .order(:updated_at)
        .limit(count - pool.size)
        .pluck(:id)
      pool += where(id: backfill_ids).to_a
    end

    return pool.shuffle if pool.size <= count

    weighted_sample(pool, count)
  end

  def self.weighted_sample(pool, count)
    selected = []
    remaining = pool.dup

    count.times do
      weights = remaining.map(&:fool_rate)
      total = weights.sum
      target = rand * total
      cumulative = 0.0

      remaining.each_with_index do |headline, i|
        cumulative += weights[i]
        if cumulative >= target
          selected << headline
          remaining.delete_at(i)
          break
        end
      end
    end

    selected.shuffle
  end

  private_class_method :weighted_sample
end
```

- [ ] **Step 5: Run Headline tests**

```bash
cd onion-or-not && bin/rails test test/models/headline_test.rb
```

Expected: All tests pass.

- [ ] **Step 6: Write Game model tests**

`test/models/game_test.rb`:

```ruby
require "test_helper"

class GameTest < ActiveSupport::TestCase
  test "current_position returns 1 when no guesses" do
    game = games(:active_game)
    assert_equal 1, game.current_position
  end

  test "current_position returns next position after guesses" do
    game = games(:completed_game)
    assert_equal 2, game.current_position
  end

  test "completed? returns false when completed_at is nil" do
    game = games(:active_game)
    assert_not game.completed?
  end

  test "completed? returns true when completed_at is set" do
    game = games(:completed_game)
    assert game.completed?
  end

  test "current_headline returns nil when game is complete" do
    game = games(:active_game)
    game.update!(completed_at: Time.current)
    assert_nil game.current_headline
  end
end
```

- [ ] **Step 7: Implement Game model**

`app/models/game.rb`:

```ruby
class Game < ApplicationRecord
  has_many :guesses, -> { order(:position) }, dependent: :destroy

  validates :cookie_token, :started_at, presence: true

  ROUNDS = 7

  def current_position
    guesses.count + 1
  end

  def current_headline
    return nil if completed?
    guess_at_current = guesses.find_by(position: current_position)
    return nil if guess_at_current.nil?
    guess_at_current.headline
  end

  def headline_at(position)
    guesses.find_by(position: position)&.headline
  end

  def completed?
    completed_at.present?
  end

  def all_guessed?
    guesses.count >= ROUNDS
  end

  def record_score!
    update!(
      score: guesses.where(correct: true).count,
      completed_at: Time.current
    )
  end

  def headline_ids
    guesses.pluck(:headline_id)
  end
end
```

- [ ] **Step 8: Run Game tests**

```bash
cd onion-or-not && bin/rails test test/models/game_test.rb
```

Expected: All tests pass.

- [ ] **Step 9: Write Guess model tests**

`test/models/guess_test.rb`:

```ruby
require "test_helper"

class GuessTest < ActiveSupport::TestCase
  test "belongs to game and headline" do
    guess = guesses(:completed_guess_one)
    assert_equal games(:completed_game), guess.game
    assert_equal headlines(:onion_headline), guess.headline
  end

  test "validates presence of position and is_onion" do
    guess = Guess.new(game: games(:active_game), headline: headlines(:real_headline))
    assert_not guess.valid?
    assert_includes guess.errors[:position], "can't be blank"
  end
end
```

- [ ] **Step 10: Implement Guess model**

`app/models/guess.rb`:

```ruby
class Guess < ApplicationRecord
  belongs_to :game
  belongs_to :headline

  validates :position, presence: true,
    uniqueness: { scope: :game_id },
    inclusion: { in: 1..Game::ROUNDS }
  validates :is_onion, inclusion: { in: [true, false] }
  validates :correct, inclusion: { in: [true, false] }
end
```

- [ ] **Step 11: Run all model tests**

```bash
cd onion-or-not && bin/rails test test/models/
```

Expected: All tests pass.

- [ ] **Step 12: Commit**

```bash
cd onion-or-not && git add -A
git commit -m "Add Headline, Game, and Guess models with tests"
```

---

## Task 4: Cookie Token Concern

**Files:**
- Modify: `app/controllers/application_controller.rb`
- Create: `test/controllers/application_controller_test.rb`

- [ ] **Step 1: Write test**

`test/controllers/application_controller_test.rb`:

```ruby
require "test_helper"

class ApplicationControllerTest < ActionDispatch::IntegrationTest
  test "visiting any page sets a cookie_token cookie" do
    get root_path
    assert cookies[:cookie_token].present?
  end

  test "subsequent visits reuse the same cookie_token" do
    get root_path
    first_token = cookies[:cookie_token]
    get root_path
    assert_equal first_token, cookies[:cookie_token]
  end
end
```

Note: This test requires routes and the root page to exist. We'll set up a minimal route first.

- [ ] **Step 2: Set up routes**

`config/routes.rb`:

```ruby
Rails.application.routes.draw do
  root "games#new"

  resources :games, only: [:new, :create, :show] do
    resource :summary, only: [:show], controller: "games/summaries"
    resources :guesses, only: [:create], controller: "games/guesses"
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
```

- [ ] **Step 3: Create minimal GamesController for the test to run**

`app/controllers/games_controller.rb`:

```ruby
class GamesController < ApplicationController
  def new
  end
end
```

Create a minimal view `app/views/games/new.html.erb`:

```erb
<h1>Onion Or Not?</h1>
```

- [ ] **Step 4: Implement cookie token in ApplicationController**

`app/controllers/application_controller.rb`:

```ruby
class ApplicationController < ActionController::Base
  before_action :ensure_cookie_token

  private

  def cookie_token
    cookies[:cookie_token]
  end

  def ensure_cookie_token
    return if cookies[:cookie_token].present?
    cookies.permanent[:cookie_token] = SecureRandom.uuid
  end
end
```

- [ ] **Step 5: Run the test**

```bash
cd onion-or-not && bin/rails test test/controllers/application_controller_test.rb
```

Expected: All tests pass.

- [ ] **Step 6: Commit**

```bash
cd onion-or-not && git add -A
git commit -m "Add cookie token for anonymous player tracking"
```

---

## Task 5: GamesController — New and Create

**Files:**
- Modify: `app/controllers/games_controller.rb`
- Create: `test/controllers/games_controller_test.rb`

- [ ] **Step 1: Write tests**

`test/controllers/games_controller_test.rb`:

```ruby
require "test_helper"

class GamesControllerTest < ActionDispatch::IntegrationTest
  test "GET new renders landing page" do
    get root_path
    assert_response :success
    assert_select "h1", /Onion Or Not/
  end

  test "POST create starts a new game and redirects to show" do
    post games_path
    assert_response :redirect

    game = Game.last
    assert_not_nil game
    assert_equal 7, game.guesses.count
    assert game.guesses.all? { |g| g.correct == false && g.is_onion == false }
    follow_redirect!
    assert_response :success
  end

  test "POST create assigns headlines to game positions 1-7" do
    post games_path
    game = Game.last
    positions = game.guesses.pluck(:position).sort
    assert_equal [1, 2, 3, 4, 5, 6, 7], positions
  end

  test "GET show displays current headline" do
    post games_path
    game = Game.last
    get game_path(game)
    assert_response :success
    first_headline = game.guesses.find_by(position: 1).headline
    assert_select "turbo-frame#game_round"
  end

  test "GET show redirects to summary when game is completed" do
    game = games(:completed_game)
    game.update!(completed_at: Time.current)
    cookies[:cookie_token] = game.cookie_token
    get game_path(game)
    assert_redirected_to game_summary_path(game)
  end
end
```

- [ ] **Step 2: Run tests to verify they fail**

```bash
cd onion-or-not && bin/rails test test/controllers/games_controller_test.rb
```

Expected: Failures.

- [ ] **Step 3: Implement GamesController**

`app/controllers/games_controller.rb`:

```ruby
class GamesController < ApplicationController
  def new
  end

  def create
    seen_headline_ids = Game.where(cookie_token: cookie_token)
      .joins(:guesses)
      .pluck("guesses.headline_id")
      .uniq

    headlines = Headline.weighted_selection(
      count: Game::ROUNDS,
      exclude_ids: seen_headline_ids
    )

    game = Game.create!(
      cookie_token: cookie_token,
      started_at: Time.current
    )

    headlines.each_with_index do |headline, index|
      game.guesses.create!(
        headline: headline,
        position: index + 1,
        is_onion: false,
        correct: false
      )
    end

    redirect_to game_path(game)
  end

  def show
    @game = Game.find(params[:id])

    if @game.completed?
      redirect_to game_summary_path(@game)
      return
    end

    @current_guess = @game.guesses.find_by(position: @game.current_position)
    @current_headline = @current_guess&.headline
  end
end
```

Note: We pre-create all 7 `Guess` records at game start with placeholder values (`is_onion: false, correct: false`). When the user actually guesses, we update the existing record. This simplifies tracking which headlines are assigned to which positions.

- [ ] **Step 4: Create the show view**

`app/views/games/show.html.erb`:

```erb
<div class="max-w-2xl mx-auto px-4 py-8">
  <div class="text-center mb-4 text-sm text-gray-500">
    Question <%= @game.current_position %> of <%= Game::ROUNDS %>
  </div>

  <%= turbo_frame_tag "game_round" do %>
    <%= render "headline", game: @game, headline: @current_headline %>
  <% end %>
</div>
```

`app/views/games/_headline.html.erb`:

```erb
<div class="text-center">
  <h2 class="text-2xl font-bold mb-8 leading-tight">
    "<%= headline.title %>"
  </h2>

  <div class="flex justify-center gap-4">
    <%= button_to "🧅 The Onion",
      game_guesses_path(game),
      params: { guess: { is_onion: true } },
      class: "px-8 py-4 bg-amber-500 hover:bg-amber-600 text-white font-bold rounded-lg text-lg transition" %>

    <%= button_to "📰 Real News",
      game_guesses_path(game),
      params: { guess: { is_onion: false } },
      class: "px-8 py-4 bg-blue-500 hover:bg-blue-600 text-white font-bold rounded-lg text-lg transition" %>
  </div>
</div>
```

- [ ] **Step 5: Run tests**

```bash
cd onion-or-not && bin/rails test test/controllers/games_controller_test.rb
```

Expected: All tests pass.

- [ ] **Step 6: Commit**

```bash
cd onion-or-not && git add -A
git commit -m "Add GamesController with new, create, and show actions"
```

---

## Task 6: GuessesController — Submit a Guess

**Files:**
- Create: `app/controllers/games/guesses_controller.rb`
- Create: `app/views/games/_reveal.html.erb`
- Create: `test/controllers/games/guesses_controller_test.rb`

- [ ] **Step 1: Write tests**

`test/controllers/games/guesses_controller_test.rb`:

```ruby
require "test_helper"

class Games::GuessesControllerTest < ActionDispatch::IntegrationTest
  setup do
    post games_path
    @game = Game.last
  end

  test "POST create updates the current guess with user's answer" do
    first_guess = @game.guesses.find_by(position: 1)
    headline = first_guess.headline
    correct_answer = headline.onion?

    post game_guesses_path(@game), params: { guess: { is_onion: correct_answer } }
    assert_response :success

    first_guess.reload
    assert_equal correct_answer, first_guess.is_onion
    assert first_guess.correct
  end

  test "POST create increments headline times_shown" do
    first_guess = @game.guesses.find_by(position: 1)
    headline = first_guess.headline
    original_shown = headline.times_shown

    post game_guesses_path(@game), params: { guess: { is_onion: headline.onion? } }

    headline.reload
    assert_equal original_shown + 1, headline.times_shown
  end

  test "POST create increments times_fooled on incorrect guess" do
    first_guess = @game.guesses.find_by(position: 1)
    headline = first_guess.headline
    original_fooled = headline.times_fooled
    wrong_answer = !headline.onion?

    post game_guesses_path(@game), params: { guess: { is_onion: wrong_answer } }

    headline.reload
    assert_equal original_fooled + 1, headline.times_fooled
  end

  test "POST create does not increment times_fooled on correct guess" do
    first_guess = @game.guesses.find_by(position: 1)
    headline = first_guess.headline
    original_fooled = headline.times_fooled

    post game_guesses_path(@game), params: { guess: { is_onion: headline.onion? } }

    headline.reload
    assert_equal original_fooled, headline.times_fooled
  end

  test "POST create renders reveal partial via Turbo Frame" do
    post game_guesses_path(@game),
      params: { guess: { is_onion: true } },
      headers: { "Turbo-Frame" => "game_round" }
    assert_response :success
    assert_select "turbo-frame#game_round"
  end
end
```

- [ ] **Step 2: Run tests to verify they fail**

```bash
cd onion-or-not && bin/rails test test/controllers/games/guesses_controller_test.rb
```

Expected: Failures.

- [ ] **Step 3: Create the controller directory**

```bash
mkdir -p onion-or-not/app/controllers/games
```

- [ ] **Step 4: Implement GuessesController**

`app/controllers/games/guesses_controller.rb`:

```ruby
class Games::GuessesController < ApplicationController
  def create
    @game = Game.find(params[:game_id])
    @guess = @game.guesses.find_by!(position: @game.current_position)
    @headline = @guess.headline

    user_said_onion = ActiveModel::Type::Boolean.new.cast(params[:guess][:is_onion])
    correct = user_said_onion == @headline.onion?

    @guess.update!(is_onion: user_said_onion, correct: correct)

    @headline.increment!(:times_shown)
    @headline.increment!(:times_fooled) unless correct

    if @game.all_guessed?
      @game.record_score!
    end

    @correct = correct
    @last_round = @game.all_guessed?

    render partial: "games/reveal", locals: {
      game: @game,
      guess: @guess,
      headline: @headline,
      correct: @correct,
      last_round: @last_round
    }
  end
end
```

- [ ] **Step 5: Create reveal partial**

`app/views/games/_reveal.html.erb`:

```erb
<turbo-frame id="game_round">
  <div class="text-center">
    <div class="mb-4">
      <% if correct %>
        <span class="text-2xl font-bold text-green-600">Correct!</span>
      <% else %>
        <span class="text-2xl font-bold text-red-600">Wrong!</span>
      <% end %>
    </div>

    <h2 class="text-xl font-bold mb-2 leading-tight">
      "<%= headline.title %>"
    </h2>

    <p class="text-lg mb-4">
      This was
      <strong><%= headline.onion? ? "The Onion" : "real news" %></strong>
      <span class="text-gray-500">(<%= headline.source %>)</span>
    </p>

    <% if headline.thumbnail.attached? %>
      <div class="mb-4">
        <%= image_tag headline.thumbnail.variant(resize_to_fill: [400, 300]),
          class: "rounded-lg mx-auto", alt: headline.title %>
      </div>
    <% end %>

    <% if headline.summary.present? %>
      <p class="text-gray-700 mb-4 text-left max-w-lg mx-auto">
        <%= headline.summary %>
      </p>
    <% end %>

    <p class="mb-6">
      <%= link_to "Read the original article →", headline.source_url,
        target: "_blank", rel: "noopener",
        class: "text-blue-500 hover:text-blue-700 underline" %>
    </p>

    <% if last_round %>
      <%= link_to "See Your Results",
        game_summary_path(game),
        class: "px-8 py-4 bg-green-500 hover:bg-green-600 text-white font-bold rounded-lg text-lg inline-block transition" %>
    <% else %>
      <%= link_to "Next Question →",
        game_path(game),
        data: { turbo_frame: "game_round" },
        class: "px-8 py-4 bg-indigo-500 hover:bg-indigo-600 text-white font-bold rounded-lg text-lg inline-block transition" %>
    <% end %>
  </div>
</turbo-frame>
```

- [ ] **Step 6: Run tests**

```bash
cd onion-or-not && bin/rails test test/controllers/games/guesses_controller_test.rb
```

Expected: All tests pass.

- [ ] **Step 7: Commit**

```bash
cd onion-or-not && git add -A
git commit -m "Add GuessesController with reveal flow via Turbo Frame"
```

---

## Task 7: SummariesController — End of Game

**Files:**
- Create: `app/controllers/games/summaries_controller.rb`
- Create: `app/views/games/summaries/show.html.erb`
- Create: `test/controllers/games/summaries_controller_test.rb`

- [ ] **Step 1: Write tests**

`test/controllers/games/summaries_controller_test.rb`:

```ruby
require "test_helper"

class Games::SummariesControllerTest < ActionDispatch::IntegrationTest
  test "GET show displays score and all guesses" do
    game = games(:completed_game)
    cookies[:cookie_token] = game.cookie_token
    get game_summary_path(game)
    assert_response :success
    assert_select ".score"
  end

  test "GET show redirects to game if not completed" do
    game = games(:active_game)
    cookies[:cookie_token] = game.cookie_token
    get game_summary_path(game)
    assert_redirected_to game_path(game)
  end
end
```

- [ ] **Step 2: Run tests to verify they fail**

```bash
cd onion-or-not && bin/rails test test/controllers/games/summaries_controller_test.rb
```

Expected: Failures.

- [ ] **Step 3: Create the controller directory and implement**

```bash
mkdir -p onion-or-not/app/views/games/summaries
```

`app/controllers/games/summaries_controller.rb`:

```ruby
class Games::SummariesController < ApplicationController
  def show
    @game = Game.find(params[:game_id])

    unless @game.completed?
      redirect_to game_path(@game)
      return
    end

    @guesses = @game.guesses.includes(:headline).order(:position)
  end
end
```

- [ ] **Step 4: Create the summary view**

`app/views/games/summaries/show.html.erb`:

```erb
<div class="max-w-2xl mx-auto px-4 py-8">
  <div class="text-center mb-8">
    <h1 class="text-3xl font-bold mb-2">Game Over!</h1>
    <div class="score text-5xl font-bold mb-2">
      <%= @game.score %> / <%= Game::ROUNDS %>
    </div>
    <p class="text-gray-500">
      <%= case @game.score
          when 7 then "Perfect! Are you a journalist?"
          when 5..6 then "Impressive! You've got a nose for news."
          when 3..4 then "Not bad! The line between satire and reality is thin."
          when 1..2 then "Tough luck! These headlines are tricky."
          else "Ouch! Better luck next time."
          end %>
    </p>
  </div>

  <div class="space-y-4">
    <% @guesses.each do |guess| %>
      <div class="border rounded-lg p-4 <%= guess.correct? ? 'border-green-300 bg-green-50' : 'border-red-300 bg-red-50' %>">
        <div class="flex items-start justify-between mb-2">
          <span class="text-sm font-medium <%= guess.correct? ? 'text-green-700' : 'text-red-700' %>">
            #<%= guess.position %> — <%= guess.correct? ? "Correct" : "Wrong" %>
          </span>
          <span class="text-xs text-gray-500"><%= guess.headline.source %></span>
        </div>

        <h3 class="font-bold mb-1"><%= guess.headline.title %></h3>

        <p class="text-sm text-gray-600 mb-2">
          You said: <strong><%= guess.is_onion? ? "The Onion" : "Real News" %></strong>
          · Actually: <strong><%= guess.headline.onion? ? "The Onion" : "Real News" %></strong>
        </p>

        <%= link_to "Read article →", guess.headline.source_url,
          target: "_blank", rel: "noopener",
          class: "text-sm text-blue-500 hover:text-blue-700 underline" %>
      </div>
    <% end %>
  </div>

  <div class="text-center mt-8">
    <%= link_to "Play Again",
      root_path,
      class: "px-8 py-4 bg-indigo-500 hover:bg-indigo-600 text-white font-bold rounded-lg text-lg inline-block transition" %>
  </div>
</div>
```

- [ ] **Step 5: Run tests**

```bash
cd onion-or-not && bin/rails test test/controllers/games/summaries_controller_test.rb
```

Expected: All tests pass.

- [ ] **Step 6: Commit**

```bash
cd onion-or-not && git add -A
git commit -m "Add game summary page with scorecard and results"
```

---

## Task 8: Landing Page

**Files:**
- Modify: `app/views/games/new.html.erb`
- Modify: `app/views/layouts/application.html.erb`

- [ ] **Step 1: Update the landing page**

`app/views/games/new.html.erb`:

```erb
<div class="min-h-screen flex items-center justify-center">
  <div class="text-center max-w-lg px-4">
    <h1 class="text-5xl font-extrabold mb-4">🧅 Onion Or Not?</h1>
    <p class="text-xl text-gray-600 mb-8">
      Can you tell the difference between a real headline and one from The Onion?
      You'll see 7 headlines. Guess which are satire and which are real.
    </p>

    <%= button_to "Play",
      games_path,
      method: :post,
      class: "px-10 py-5 bg-indigo-500 hover:bg-indigo-600 text-white font-bold rounded-xl text-2xl transition shadow-lg" %>
  </div>
</div>
```

- [ ] **Step 2: Update application layout for Tailwind baseline**

In `app/views/layouts/application.html.erb`, update the `<body>` tag:

```erb
<body class="bg-gray-50 text-gray-900 antialiased">
  <%= yield %>
</body>
```

- [ ] **Step 3: Verify in browser**

```bash
cd onion-or-not && bin/dev
```

Visit `http://localhost:3000`. Expected: Landing page renders with styled "Play" button.

- [ ] **Step 4: Commit**

```bash
cd onion-or-not && git add -A
git commit -m "Style landing page and application layout with Tailwind"
```

---

## Task 9: Headline Fetcher — Base Source

**Files:**
- Create: `lib/headline_fetcher.rb`
- Create: `lib/headline_fetcher/base_source.rb`
- Create: `test/lib/headline_fetcher/base_source_test.rb`

- [ ] **Step 1: Write tests**

`test/lib/headline_fetcher/base_source_test.rb`:

```ruby
require "test_helper"
require "headline_fetcher/base_source"

class HeadlineFetcher::BaseSourceTest < ActiveSupport::TestCase
  class TestSource < HeadlineFetcher::BaseSource
    def feed_url = "https://example.com/feed.xml"
    def source_name = "test"
    def body_css_selector = ".article-body > p"
  end

  test "parse_feed_item extracts title, link, guid, and published_at" do
    item = OpenStruct.new(
      title: OpenStruct.new(content: "Test Headline"),
      link: OpenStruct.new(href: "https://example.com/article"),
      guid: OpenStruct.new(content: "guid-123"),
      pubDate: OpenStruct.new(content: "Mon, 24 Mar 2026 12:00:00 GMT")
    )

    source = TestSource.new
    result = source.send(:parse_feed_item, item)

    assert_equal "Test Headline", result[:title]
    assert_equal "https://example.com/article", result[:source_url]
    assert_equal "guid-123", result[:rss_guid]
  end

  test "skips items that already exist by rss_guid" do
    source = TestSource.new
    existing_guid = headlines(:onion_headline).rss_guid
    assert source.send(:already_exists?, existing_guid)
  end
end
```

- [ ] **Step 2: Run tests to verify they fail**

```bash
cd onion-or-not && bin/rails test test/lib/headline_fetcher/base_source_test.rb
```

Expected: Failures.

- [ ] **Step 3: Create directory structure**

```bash
mkdir -p onion-or-not/lib/headline_fetcher
mkdir -p onion-or-not/test/lib/headline_fetcher
```

- [ ] **Step 4: Implement BaseSource**

`lib/headline_fetcher/base_source.rb`:

```ruby
require "rss"
require "net/http"
require "nokogiri"
require "open-uri"

module HeadlineFetcher
  class BaseSource
    TIMEOUT = 10

    def fetch!
      feed = fetch_feed
      return if feed.nil?

      items = feed.items || feed.entries || []
      Rails.logger.info "[HeadlineFetcher] #{source_name}: #{items.size} items in feed"

      items.each do |item|
        process_item(item)
      rescue => e
        Rails.logger.warn "[HeadlineFetcher] #{source_name}: Skipping item — #{e.message}"
      end
    end

    def feed_url
      raise NotImplementedError
    end

    def source_name
      raise NotImplementedError
    end

    def body_css_selector
      raise NotImplementedError
    end

    private

    def fetch_feed
      uri = URI(feed_url)
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: TIMEOUT, read_timeout: TIMEOUT) do |http|
        http.get(uri.request_uri, "User-Agent" => "OnionOrNot/1.0")
      end
      RSS::Parser.parse(response.body, false)
    rescue => e
      Rails.logger.error "[HeadlineFetcher] #{source_name}: Feed fetch failed — #{e.message}"
      nil
    end

    def process_item(item)
      attrs = parse_feed_item(item)
      return if already_exists?(attrs[:rss_guid])

      scraped = scrape_article(attrs[:source_url])
      attrs.merge!(scraped)

      headline = Headline.create!(attrs.except(:thumbnail_url))

      if attrs[:thumbnail_url].present?
        attach_thumbnail(headline, attrs[:thumbnail_url])
      end

      Rails.logger.info "[HeadlineFetcher] #{source_name}: Saved '#{headline.title}'"
    end

    def parse_feed_item(item)
      {
        title: extract_title(item),
        source_url: extract_link(item),
        rss_guid: extract_guid(item),
        published_at: extract_date(item),
        source: source_name
      }
    end

    def extract_title(item)
      item.title.respond_to?(:content) ? item.title.content : item.title.to_s
    end

    def extract_link(item)
      if item.respond_to?(:link) && item.link.respond_to?(:href)
        item.link.href
      elsif item.respond_to?(:link)
        item.link.to_s
      end
    end

    def extract_guid(item)
      if item.respond_to?(:guid)
        item.guid.respond_to?(:content) ? item.guid.content : item.guid.to_s
      else
        extract_link(item)
      end
    end

    def extract_date(item)
      raw = if item.respond_to?(:pubDate)
        item.pubDate
      elsif item.respond_to?(:published)
        item.published
      end
      raw.respond_to?(:content) ? Time.parse(raw.content.to_s) : raw
    rescue
      nil
    end

    def scrape_article(url)
      uri = URI(url)
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: TIMEOUT, read_timeout: TIMEOUT) do |http|
        http.get(uri.request_uri, "User-Agent" => "OnionOrNot/1.0")
      end

      doc = Nokogiri::HTML(response.body)

      summary = doc.css(body_css_selector)
        .first(2)
        .map { |p| p.text.strip }
        .reject(&:blank?)
        .join("\n\n")

      thumbnail_url = doc.at('meta[property="og:image"]')&.[]("content")

      { summary: summary.presence, thumbnail_url: thumbnail_url }
    rescue => e
      Rails.logger.warn "[HeadlineFetcher] #{source_name}: Scrape failed for #{url} — #{e.message}"
      { summary: nil, thumbnail_url: nil }
    end

    def attach_thumbnail(headline, image_url)
      uri = URI(image_url)
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: TIMEOUT, read_timeout: TIMEOUT) do |http|
        http.get(uri.request_uri, "User-Agent" => "OnionOrNot/1.0")
      end

      content_type = response["Content-Type"] || "image/jpeg"
      extension = content_type.split("/").last.split(";").first
      filename = "thumbnail_#{headline.id}.#{extension}"

      headline.thumbnail.attach(
        io: StringIO.new(response.body),
        filename: filename,
        content_type: content_type
      )
    rescue => e
      Rails.logger.warn "[HeadlineFetcher] #{source_name}: Thumbnail download failed — #{e.message}"
    end

    def already_exists?(guid)
      Headline.exists?(rss_guid: guid)
    end
  end
end
```

- [ ] **Step 5: Run tests**

```bash
cd onion-or-not && bin/rails test test/lib/headline_fetcher/base_source_test.rb
```

Expected: All tests pass.

- [ ] **Step 6: Commit**

```bash
cd onion-or-not && git add -A
git commit -m "Add HeadlineFetcher::BaseSource with RSS parsing and scraping"
```

---

## Task 10: Headline Fetcher — Source Implementations

**Files:**
- Create: `lib/headline_fetcher/onion_source.rb`
- Create: `lib/headline_fetcher/upi_source.rb`
- Create: `lib/headline_fetcher/sky_news_source.rb`

- [ ] **Step 1: Implement OnionSource**

`lib/headline_fetcher/onion_source.rb`:

```ruby
require "headline_fetcher/base_source"

module HeadlineFetcher
  class OnionSource < BaseSource
    def feed_url
      "https://theonion.com/feed/"
    end

    def source_name
      "theonion"
    end

    def body_css_selector
      ".entry-content p"
    end
  end
end
```

- [ ] **Step 2: Implement UpiSource**

`lib/headline_fetcher/upi_source.rb`:

```ruby
require "headline_fetcher/base_source"

module HeadlineFetcher
  class UpiSource < BaseSource
    def feed_url
      "https://rss.upi.com/news/odd_news.rss"
    end

    def source_name
      "upi"
    end

    def body_css_selector
      'article[itemprop="articleBody"] > p'
    end
  end
end
```

- [ ] **Step 3: Implement SkyNewsSource**

`lib/headline_fetcher/sky_news_source.rb`:

```ruby
require "headline_fetcher/base_source"

module HeadlineFetcher
  class SkyNewsSource < BaseSource
    def feed_url
      "https://feeds.skynews.com/feeds/rss/strange.xml"
    end

    def source_name
      "skynews"
    end

    def body_css_selector
      ".sdc-article-body > p"
    end
  end
end
```

- [ ] **Step 4: Commit**

```bash
cd onion-or-not && git add -A
git commit -m "Add Onion, UPI, and Sky News source implementations"
```

---

## Task 11: Headline Fetcher — Orchestrator and Rake Task

**Files:**
- Create: `lib/headline_fetcher.rb`
- Create: `lib/tasks/headlines.rake`
- Create: `test/lib/headline_fetcher_test.rb`

- [ ] **Step 1: Write test**

`test/lib/headline_fetcher_test.rb`:

```ruby
require "test_helper"
require "headline_fetcher"

class HeadlineFetcherTest < ActiveSupport::TestCase
  test "sources returns all three source instances" do
    sources = HeadlineFetcher.sources
    assert_equal 3, sources.size
    assert_kind_of HeadlineFetcher::OnionSource, sources[0]
    assert_kind_of HeadlineFetcher::UpiSource, sources[1]
    assert_kind_of HeadlineFetcher::SkyNewsSource, sources[2]
  end
end
```

- [ ] **Step 2: Run test to verify it fails**

```bash
cd onion-or-not && bin/rails test test/lib/headline_fetcher_test.rb
```

Expected: Failure.

- [ ] **Step 3: Implement orchestrator**

`lib/headline_fetcher.rb`:

```ruby
require "headline_fetcher/onion_source"
require "headline_fetcher/upi_source"
require "headline_fetcher/sky_news_source"

module HeadlineFetcher
  def self.fetch_all!
    sources.each do |source|
      Rails.logger.info "[HeadlineFetcher] Fetching from #{source.source_name}..."
      source.fetch!
    end
  end

  def self.sources
    [
      OnionSource.new,
      UpiSource.new,
      SkyNewsSource.new
    ]
  end
end
```

- [ ] **Step 4: Run test**

```bash
cd onion-or-not && bin/rails test test/lib/headline_fetcher_test.rb
```

Expected: Pass.

- [ ] **Step 5: Create rake task**

`lib/tasks/headlines.rake`:

```ruby
namespace :headlines do
  desc "Fetch headlines from all RSS sources"
  task fetch: :environment do
    require "headline_fetcher"

    puts "Fetching headlines..."
    before_count = Headline.count
    HeadlineFetcher.fetch_all!
    after_count = Headline.count
    puts "Done. #{after_count - before_count} new headlines added (#{after_count} total)."
  end
end
```

- [ ] **Step 6: Verify rake task loads**

```bash
cd onion-or-not && bin/rails -T headlines
```

Expected: Shows `rake headlines:fetch`.

- [ ] **Step 7: Commit**

```bash
cd onion-or-not && git add -A
git commit -m "Add HeadlineFetcher orchestrator and rake task"
```

---

## Task 12: System Test — Full Game Flow

**Files:**
- Create: `test/system/game_flow_test.rb`

- [ ] **Step 1: Write system test**

`test/system/game_flow_test.rb`:

```ruby
require "application_system_test_case"

class GameFlowTest < ApplicationSystemTestCase
  test "full game flow from landing to summary" do
    visit root_path
    assert_text "Onion Or Not?"

    click_on "Play"

    Game::ROUNDS.times do |i|
      assert_text "Question #{i + 1} of #{Game::ROUNDS}"

      # Always guess "The Onion"
      click_on "The Onion"

      # Should see reveal
      assert_text("Correct!").or(assert_text("Wrong!"))

      if i < Game::ROUNDS - 1
        click_on "Next Question"
      else
        click_on "See Your Results"
      end
    end

    # Should be on summary page
    assert_text "Game Over!"
    assert_text "/ #{Game::ROUNDS}"
    assert_text "Play Again"
  end
end
```

- [ ] **Step 2: Run system test**

```bash
cd onion-or-not && bin/rails test:system
```

Expected: Test passes (may need headlines in database — fixtures are loaded automatically).

- [ ] **Step 3: Commit**

```bash
cd onion-or-not && git add -A
git commit -m "Add system test for full game flow"
```

---

## Task 13: Manual Smoke Test — Fetch Real Headlines and Play

- [ ] **Step 1: Fetch real headlines**

```bash
cd onion-or-not && bin/rails headlines:fetch
```

Expected: Output showing new headlines added from each source. Check for errors in the output.

- [ ] **Step 2: Verify headlines in database**

```bash
cd onion-or-not && bin/rails runner "puts Headline.group(:source).count.inspect"
```

Expected: Hash showing counts per source, e.g., `{"theonion"=>10, "upi"=>15, "skynews"=>8}`.

- [ ] **Step 3: Play the game in a browser**

```bash
cd onion-or-not && bin/dev
```

Visit `http://localhost:3000`. Play through a full game:
- Verify headlines display one at a time
- Verify guess buttons work and reveal shows correct/incorrect
- Verify thumbnails appear (where available)
- Verify summary page shows score and all headlines
- Verify "Play Again" works and avoids showing same headlines

- [ ] **Step 4: Fix any issues found**

Address any scraping selector issues, display bugs, or flow problems encountered during the smoke test.

- [ ] **Step 5: Final commit**

```bash
cd onion-or-not && git add -A
git commit -m "Fix issues found during smoke testing"
```

---

## RSS Source Reference

| Source | Feed URL | Body Selector | Has og:image | RSS Image Field |
|--------|----------|---------------|--------------|-----------------|
| The Onion | `https://theonion.com/feed/` | `.entry-content p` | Yes | No (use og:image) |
| UPI Odd News | `https://rss.upi.com/news/odd_news.rss` | `article[itemprop="articleBody"] > p` | Yes | `media:content`, `media:thumbnail` |
| Sky News Strange | `https://feeds.skynews.com/feeds/rss/strange.xml` | `.sdc-article-body > p` | Yes | `enclosure`, `media:thumbnail` |
