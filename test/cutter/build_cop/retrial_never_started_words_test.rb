# frozen_string_literal: true

require "test_helper"
require "support/never_started_test_case"

class BuildCopRetrialNeverStartedWordsTest < NeverStartedTestCase
  def test_says_that_it_starts_ci_there_again
    never_started(NOW - 60)

    assert_match(/never started. The failure may have ended, so the build cop starts the workflow there again\.\z/,
                 decision.summary)
  end

  def test_says_that_ci_never_started_there
    never_started(NOW - (2 * HOUR), NOW - HOUR + 1)

    assert_includes decision.summary, "doesn't get as far as test in CI run [10](#{PAGE}/10), where CI never started"
  end
end
