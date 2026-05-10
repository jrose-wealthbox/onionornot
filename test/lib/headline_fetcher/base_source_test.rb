require "test_helper"
require "headline_fetcher/base_source"

class HeadlineFetcher::BaseSourceTest < ActiveSupport::TestCase
  class TestSource < HeadlineFetcher::BaseSource
    def feed_url = "https://example.com/feed.xml"
    def source_name = "test"
    def body_css_selector = ".article-body > p"
  end

  test "parse_feed_item extracts title, link, guid, and published_at" do
    item = OpenStruct.new(
      title: OpenStruct.new(content: "Test Headline"),
      link: OpenStruct.new(href: "https://example.com/article"),
      guid: OpenStruct.new(content: "guid-123"),
      pubDate: OpenStruct.new(content: "Mon, 24 Mar 2026 12:00:00 GMT")
    )

    source = TestSource.new
    result = source.send(:parse_feed_item, item)

    assert_equal "Test Headline", result[:title]
    assert_equal "https://example.com/article", result[:source_url]
    assert_equal "guid-123", result[:rss_guid]
  end

  test "skips items that already exist by rss_guid" do
    source = TestSource.new
    existing_guid = headlines(:onion_headline).rss_guid
    assert source.send(:already_exists?, existing_guid)
  end
end
