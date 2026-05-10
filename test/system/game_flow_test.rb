require "application_system_test_case"

class GameFlowTest < ApplicationSystemTestCase
  test "full game flow from landing to summary" do
    visit root_path
    assert_text "Onion Or Not?"

    click_on "Play"

    # After full page load, question counter is visible
    assert_text "Question 1 of #{Game::ROUNDS}"

    Game::ROUNDS.times do |i|
      # Always guess "The Onion"
      click_on "The Onion"

      # Should see reveal
      assert page.has_text?("Correct!") || page.has_text?("Wrong!")

      if i < Game::ROUNDS - 1
        click_on "Next Question"
        # After Turbo Frame navigation, wait for buttons to appear
        assert_text "The Onion"
      else
        click_on "See Your Results"
      end
    end

    # Should be on summary page
    assert_text "Game Over!"
    assert_text "/ #{Game::ROUNDS}"
    assert_text "Play Again"
  end
end
