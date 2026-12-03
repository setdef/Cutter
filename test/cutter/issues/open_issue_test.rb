# frozen_string_literal: true

require "test_helper"
require "cutter/issues/marker"
require "support/fake_tracker"

class IssuesOpenIssueTest < Minitest::Test
  ISSUE = FakeTracker.issue(12, "<!-- cutter-issue build-cop+trunk -->\n\nText")

  def test_is_for_the_problem_its_body_names
    assert ISSUE.for?(Cutter::Issues::Marker.new("build-cop trunk"))
  end

  def test_is_for_no_other_problem
    refute ISSUE.for?(Cutter::Issues::Marker.new("build-cop release/1.0"))
  end

  def test_shows_as_the_address_of_its_page
    assert_equal "https://github.com/acme/invoice/issues/12", ISSUE.to_s
  end
end
