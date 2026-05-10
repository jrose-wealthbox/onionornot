require "digest"
require "fileutils"
require "yaml"

# Exports Headline records (and their Active Storage thumbnails) into
# db/seeds/headlines.yml + db/seeds/thumbnails/ so that `bin/rails db:seed`
# can reconstruct the dataset without re-scraping the source sites.
class SeedDumper
  SEED_DIR = Rails.root.join("db", "seeds")
  THUMBNAIL_DIR = SEED_DIR.join("thumbnails")

  def dump_headlines!
    FileUtils.mkdir_p(THUMBNAIL_DIR)

    records = Headline.with_attached_thumbnail.order(:id).map { |h| serialize(h) }

    File.write(SEED_DIR.join("headlines.yml"), records.to_yaml)
    puts "Dumped #{records.size} headlines to #{SEED_DIR.relative_path_from(Rails.root)}/headlines.yml"
    puts "Thumbnails written to #{THUMBNAIL_DIR.relative_path_from(Rails.root)}/"
  end

  private

  def serialize(headline)
    {
      "rss_guid"     => headline.rss_guid,
      "source"       => headline.source,
      "title"        => headline.title,
      "source_url"   => headline.source_url,
      "summary"      => headline.summary,
      "published_at" => headline.published_at&.iso8601,
      "active"       => headline.active,
      "times_shown"  => headline.times_shown,
      "times_fooled" => headline.times_fooled,
      "thumbnail"    => export_thumbnail(headline),
    }
  end

  def export_thumbnail(headline)
    return nil unless headline.thumbnail.attached?

    blob = headline.thumbnail.blob
    ext = File.extname(blob.filename.to_s)
    ext = ".#{blob.content_type.split('/').last.split(';').first}" if ext.blank?

    # SHA over rss_guid (not DB id) so filenames stay stable across environments
    digest = Digest::SHA256.hexdigest(headline.rss_guid)[0, 16]
    filename = "#{digest}#{ext}"
    path = THUMBNAIL_DIR.join(filename)
    File.binwrite(path, blob.download) unless File.exist?(path)

    {
      "filename"     => blob.filename.to_s,
      "content_type" => blob.content_type,
      "path"         => "thumbnails/#{filename}",
    }
  end
end
