require "test_helper"

class HeadlineTest < ActiveSupport::TestCase
  test "onion? returns true for theonion source" do
    headline = headlines(:onion_headline)
    assert headline.onion?
  end

  test "onion? returns false for non-onion source" do
    headline = headlines(:real_headline)
    assert_not headline.onion?
  end

  test "fool_rate returns times_fooled / times_shown" do
    headline = headlines(:onion_headline)
    assert_in_delta 0.7, headline.fool_rate, 0.01
  end

  test "fool_rate returns 0.5 for never-shown headlines" do
    headline = headlines(:fresh_headline)
    assert_in_delta 0.5, headline.fool_rate, 0.01
  end

  test "display_title normalizes to title case" do
    headline = Headline.new(title: "man eats at 28 michelin-star restaurants in new york")
    assert_equal "Man Eats at 28 Michelin-star Restaurants in New York", headline.display_title
  end

  test "display_title preserves first word even if it is an exception word" do
    headline = Headline.new(title: "the onion strikes again")
    assert_equal "The Onion Strikes Again", headline.display_title
  end

  test "display_title preserves acronyms and mixed case" do
    headline = Headline.new(title: "FDA Approves TSA-Friendly ChatGPT Device")
    assert_equal "FDA Approves TSA-Friendly ChatGPT Device", headline.display_title
  end

  test "weighted_selection excludes inactive headlines" do
    headlines(:onion_headline).update!(active: false)
    selected = Headline.weighted_selection(count: 7, exclude_ids: [])
    selected_ids = selected.map(&:id)
    assert_not_includes selected_ids, headlines(:onion_headline).id
  end

  test "weighted_selection returns requested number of headlines" do
    selected = Headline.weighted_selection(count: 7, exclude_ids: [])
    assert_equal 7, selected.size
  end

  test "weighted_selection excludes specified headline ids" do
    excluded = [headlines(:onion_headline).id, headlines(:real_headline).id]
    selected = Headline.weighted_selection(count: 7, exclude_ids: excluded)
    selected_ids = selected.map(&:id)
    excluded.each do |id|
      assert_not_includes selected_ids, id
    end
  end

  test "weighted_selection backfills when not enough unseen headlines" do
    all_ids = Headline.pluck(:id)
    exclude_all_but_three = all_ids[0..6]
    selected = Headline.weighted_selection(count: 7, exclude_ids: exclude_all_but_three)
    assert_equal 7, selected.size
  end
end
