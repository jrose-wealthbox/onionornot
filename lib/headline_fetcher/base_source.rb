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
