module HeadlineFetcher
  class UpiSource < BaseSource
    def feed_url
      "https://rss.upi.com/news/odd_news.rss"
    end

    def source_name
      "upi"
    end

    def body_css_selector
      'article[itemprop="articleBody"] > p'
    end
  end
end
