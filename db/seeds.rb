# Seeds Headlines from db/seeds/headlines.yml.
#
# Regenerate the source files with:  bin/rails db:seed:dump_headlines
# Load them into the current DB with: bin/rails db:seed
#
# Idempotent: headlines are upserted by rss_guid, and thumbnails are only
# re-attached when the record currently has none.

require "yaml"

seeds_dir = Rails.root.join("db", "seeds")
headlines_file = seeds_dir.join("headlines.yml")

unless headlines_file.exist?
  puts "No db/seeds/headlines.yml found — skipping headline seeding."
  puts "Run `bin/rails db:seed:dump_headlines` to generate one from the current DB."
  return
end

records = YAML.load_file(headlines_file)
puts "Seeding #{records.size} headlines..."

created = 0
updated = 0
attached = 0

records.each do |attrs|
  thumbnail = attrs["thumbnail"]
  published_at = attrs["published_at"].presence && Time.parse(attrs["published_at"])

  headline = Headline.find_or_initialize_by(rss_guid: attrs["rss_guid"])
  is_new = headline.new_record?

  headline.assign_attributes(
    source:       attrs["source"],
    title:        attrs["title"],
    source_url:   attrs["source_url"],
    summary:      attrs["summary"],
    published_at: published_at,
    active:       attrs["active"],
    times_shown:  attrs["times_shown"],
    times_fooled: attrs["times_fooled"],
  )

  if headline.changed? || is_new
    headline.save!
    is_new ? created += 1 : updated += 1
  end

  next if thumbnail.blank? || headline.thumbnail.attached?

  path = seeds_dir.join(thumbnail["path"])
  unless path.exist?
    Rails.logger.warn "[seeds] Missing thumbnail file: #{path} (rss_guid=#{headline.rss_guid})"
    next
  end

  File.open(path, "rb") do |io|
    headline.thumbnail.attach(
      io: io,
      filename: thumbnail["filename"],
      content_type: thumbnail["content_type"],
    )
  end
  attached += 1
end

puts "Done. #{created} created, #{updated} updated, #{attached} thumbnails attached."
