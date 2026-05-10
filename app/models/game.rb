class Game < ApplicationRecord
  has_many :guesses, -> { order(:position) }, dependent: :destroy

  validates :cookie_token, :started_at, presence: true

  ROUNDS = 7

  def current_position
    guesses.where(answered: true).count + 1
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
    guesses.where(answered: true).count >= ROUNDS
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
