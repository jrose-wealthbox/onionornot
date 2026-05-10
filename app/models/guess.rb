class Guess < ApplicationRecord
  belongs_to :game
  belongs_to :headline

  validates :position, presence: true,
    uniqueness: { scope: :game_id },
    inclusion: { in: 1..Game::ROUNDS }
  validates :is_onion, inclusion: { in: [true, false] }
  validates :correct, inclusion: { in: [true, false] }
end
