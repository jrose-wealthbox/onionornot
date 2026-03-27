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
      SkyNewsSource.new,
      UniladSource.new,
      MirrorSource.new
    ]
  end
end
