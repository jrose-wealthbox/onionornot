class Headline < ApplicationRecord
  has_one_attached :thumbnail

  has_many :guesses, dependent: :restrict_with_exception

  validates :title, :source, :source_url, :rss_guid, presence: true
  validates :rss_guid, uniqueness: true
  validates :source, inclusion: { in: %w[theonion upi skynews unilad mirror] }

  scope :active, -> { where(active: true) }
  scope :onion, -> { where(source: "theonion") }
  scope :real, -> { where.not(source: "theonion") }

  TITLE_CASE_EXCEPTIONS = %w[a an and as at but by for in nor of on or so the to up yet is it].to_set

  def onion?
    source == "theonion"
  end

  def display_title
    words = title.split
    words.each_with_index.map do |word, i|
      bare = word.downcase.gsub(/[^a-z]/, "")
      if i == 0 || !TITLE_CASE_EXCEPTIONS.include?(bare)
        word.sub(/[a-zA-Z]/) { |c| c.upcase }
      else
        word.downcase
      end
    end.join(" ")
  end

  def fool_rate
    return 0.5 if times_shown.zero?
    times_fooled.to_f / times_shown
  end

  def self.weighted_selection(count:, exclude_ids:)
    pool = active.where.not(id: exclude_ids).to_a

    if pool.size < count
      backfill_ids = active.where(id: exclude_ids)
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
