# frozen_string_literal: true

require "test_helper"
require "support/carry_step_test_case"

class CarryStepCutIssueTest < CarryStepTestCase
  TAGS = { "v1.1.2" => "2" * 40, "v1.2.0" => V110 }.freeze

  def test_files_an_issue_for_a_line_it_cant_cut_without_an_app
    hold_cut(differing: true)

    published("v1.2.0")

    assert_equal [["`release/1.1` needs a GitHub App, and fixes wait for it"], []], desk.settled
  end

  def test_files_an_issue_for_a_line_that_github_refuses_to_cut
    hold_cut(refuses: Cutter::GitHub::Error.new("GitHub answered 422 to POST /git/refs"))

    assert_equal [0, "GitHub answered 422 to POST /git/refs; Cutter cut no release/1.1.\n"], published("v1.2.0")
    assert_equal [["`release/1.1` was not cut, and fixes for it wait for you"], []], desk.settled
  end

  def test_files_an_issue_for_a_cut_that_a_rate_limit_stopped_since_no_later_run_cuts
    hold_cut(refuses: Cutter::GitHub::Limited.answered("POST /git/refs", 403))

    published("v1.2.0")

    assert_equal [["`release/1.1` was not cut, and fixes for it wait for you"], []], desk.settled
  end

  private

  def hold_cut(**state)
    # Trunk released 1.2.0, and no line exists.
    hold(tags: TAGS, tips: {}, branches: {}, **state)
  end
end
