namespace :headlines do
  desc "Fetch headlines from all RSS sources"
  task fetch: :environment do
    puts "Fetching headlines..."
    before_count = Headline.count
    HeadlineFetcher.fetch_all!
    after_count = Headline.count
    puts "Done. #{after_count - before_count} new headlines added (#{after_count} total)."
  end
end
