module HeadlineFetcher
  class SkyNewsSource < BaseSource
    def feed_url
      "https://feeds.skynews.com/feeds/rss/strange.xml"
    end

    def source_name
      "skynews"
    end

    def body_css_selector
      ".sdc-article-body > p"
    end
  end
end
