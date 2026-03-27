require "test_helper"
require "headline_fetcher"

class HeadlineFetcherTest < ActiveSupport::TestCase
  test "sources returns all four source instances" do
    sources = HeadlineFetcher.sources
    assert_equal 4, sources.size
    assert_kind_of HeadlineFetcher::OnionSource, sources[0]
    assert_kind_of HeadlineFetcher::UpiSource, sources[1]
    assert_kind_of HeadlineFetcher::SkyNewsSource, sources[2]
    assert_kind_of HeadlineFetcher::UniladSource, sources[3]
  end
end
