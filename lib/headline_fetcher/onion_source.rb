module HeadlineFetcher
  class OnionSource < BaseSource
    def feed_url
      "https://theonion.com/feed/"
    end

    def source_name
      "theonion"
    end

    def body_css_selector
      ".entry-content p"
    end
  end
end
