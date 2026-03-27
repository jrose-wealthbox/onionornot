module HeadlineFetcher
  class MirrorSource < BaseSource
    def feed_url
      "https://www.mirror.co.uk/news/weird-news/?service=rss"
    end

    def source_name
      "mirror"
    end

    def body_css_selector
      "p" # unused — we override process_item to use RSS description
    end

    private

    def process_item(item)
      attrs = parse_feed_item(item)
      return if already_exists?(attrs[:rss_guid])

      # Mirror's RSS description is a good summary, and article pages
      # use obfuscated CSS classes — so use the feed data directly
      attrs[:summary] = extract_description(item)

      # Thumbnail from enclosure in the RSS item
      thumbnail_url = extract_enclosure_url(item)

      headline = Headline.create!(attrs)

      if thumbnail_url.present?
        attach_thumbnail(headline, thumbnail_url)
      end

      Rails.logger.info "[HeadlineFetcher] #{source_name}: Saved '#{headline.title}'"
    end

    def extract_description(item)
      if item.respond_to?(:description)
        text = item.description.respond_to?(:content) ? item.description.content : item.description.to_s
        # Strip any HTML tags from the description
        Nokogiri::HTML.fragment(text).text.strip.presence
      end
    end

    def extract_enclosure_url(item)
      if item.respond_to?(:enclosure) && item.enclosure
        item.enclosure.url
      end
    rescue
      nil
    end
  end
end
