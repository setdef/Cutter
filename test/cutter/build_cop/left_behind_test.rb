# frozen_string_literal: true

require "test_helper"
require "support/left_behind_test_case"

class LeftBehindTest < LeftBehindTestCase
  def test_takes_cutters_commit_back_when_the_next_push_passes
    behind(GREEN, ran("failure", attempt: 2))

    assert_taken_back
  end

  def test_takes_it_back_first_when_the_next_push_fails_too
    behind(again(3, NEXT, "failure"), ran("failure", attempt: 2), jobs: { 2 => [TEST], 3 => [TEST] })

    assert_taken_back
  end

  def test_takes_it_back_when_somebody_canceled_its_run
    behind(GREEN, ran("cancelled"))

    assert_taken_back
    assert_includes decision.summary, "ended without its release"
  end

  def test_takes_it_back_when_somebody_canceled_its_run_and_nobody_pushed_since
    behind(ran("cancelled"), trunk: [PASSED, BROKE, MADE])

    assert_taken_back
  end

  def test_takes_it_back_when_its_run_passed_without_releasing_it
    behind(GREEN, ran("success"))

    assert_taken_back
    assert_includes written, "This reverts commit #{MADE.sha}.\n\n#{PAGE}/2 ended without its release.\n"
  end
end
