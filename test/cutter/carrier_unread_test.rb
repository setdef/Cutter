# frozen_string_literal: true

require "test_helper"
require "support/carrier_test_case"

class CarrierUnreadTest < CarrierTestCase
  def test_files_the_lines_issue_when_github_refuses_the_fetch_of_the_fixes
    clone_with(denied: "GitHub answered 403 to the fetch of release/1.0")

    assert_equal [["`release/1.0` can't be read, and fixes wait for you"], []],
                 [outcome.concerns.map(&:title), outcome.cleared]
  end

  def test_says_what_github_answered_and_that_nothing_was_carried
    clone_with(denied: "GitHub answered 403 to the fetch of release/1.0")

    assert_equal "::warning::GitHub answered 403 to the fetch of release/1.0, so Cutter carried no fix onto " \
                 "release/1.0.\n", said.first
  end
end
