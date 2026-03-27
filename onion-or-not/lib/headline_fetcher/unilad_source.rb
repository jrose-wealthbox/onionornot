module HeadlineFetcher
  class UniladSource < BaseSource
    def feed_url
      "https://www.unilad.com/weird.rss"
    end

    def source_name
      "unilad"
    end

    def body_css_selector
      "p"
    end

    private

    def process_item(item)
      attrs = parse_feed_item(item)
      return if already_exists?(attrs[:rss_guid])

      # UNILAD uses Atom with full HTML in <content> — extract summary and thumbnail from there
      content_html = item.content&.content.to_s
      thumbnail_url = nil
      if content_html.present?
        doc = Nokogiri::HTML(content_html)
        attrs[:summary] = doc.css("p")
          .first(2)
          .map { |p| p.text.strip }
          .reject(&:blank?)
          .join("\n\n")
          .presence
        thumbnail_url = doc.at("figure img")&.[]("src")
      end

      headline = Headline.create!(attrs)

      if thumbnail_url.present?
        attach_thumbnail(headline, thumbnail_url)
      end

      Rails.logger.info "[HeadlineFetcher] #{source_name}: Saved '#{headline.title}'"
    end

    def extract_guid(item)
      # Atom feeds use <id> instead of <guid>
      if item.respond_to?(:id) && item.id.respond_to?(:content)
        item.id.content
      else
        super
      end
    end

    def extract_date(item)
      # Atom feeds use <updated> instead of <pubDate>
      if item.respond_to?(:updated) && item.updated
        item.updated.respond_to?(:content) ? Time.parse(item.updated.content.to_s) : item.updated
      else
        super
      end
    rescue
      nil
    end

  end
end
