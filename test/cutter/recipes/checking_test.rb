# frozen_string_literal: true

require "test_helper"
require "support/homebrew_check_run"

class RecipesCheckingTest < Minitest::Test
  def test_hands_over_that_the_check_found_nothing_in_the_formula
    assert_equal [0, [[]], []], HomebrewCheckRun.of("v1.3.0").told
  end

  def test_hands_over_what_stopped_the_check
    assert_equal [0, [], ["GitHub has no published release of v1.4.0"]], HomebrewCheckRun.of("v1.4.0").told
  end

  def test_checks_nothing_for_a_pre_release
    assert_equal [0, [], []], HomebrewCheckRun.of("v2.0.0-beta.1").told
  end

  def test_hands_over_that_it_cant_read_the_releases
    assert_equal [0, [], [Cutter::ReleasesOutput::UNREAD]], HomebrewCheckRun.of(nil).told
  end
end
