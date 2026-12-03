# frozen_string_literal: true

require "test_helper"
require "support/carry_step_test_case"

class CarryStepCutRefusedTest < CarryStepTestCase
  V112 = "2" * 40
  TAGS = { "v1.1.2" => V112, "v1.2.0" => V110 }.freeze
  ISSUE = [["`release/1.1` was not cut, and fixes for it wait for you"], []].freeze

  def test_files_no_issue_when_the_cut_is_refused_because_a_person_cut_the_branch_first
    cut_refused(appears: V112)

    assert_equal [0, "release/1.1 exists already, so Cutter cut no branch.\n"], published("v1.2.0")
    assert_equal [[], []], desk.settled
  end

  def test_files_the_issue_when_the_cut_is_refused_and_the_branch_is_still_missing
    cut_refused

    published("v1.2.0")

    assert_equal ISSUE, desk.settled
  end

  def test_files_the_issue_when_the_cut_is_refused_and_github_cant_say_whether_the_branch_exists
    outage = Cutter::GitHub::Error.new("GitHub answered 502 to GET /git/ref/heads/release/1.1", status: 502)
    cut_refused(appears: outage)

    published("v1.2.0")

    assert_equal ISSUE, desk.settled
  end

  private

  def cut_refused(**state)
    refusal = Cutter::GitHub::Error.new("GitHub answered 422 to POST /git/refs", status: 422)
    hold(tags: TAGS, tips: {}, branches: {}, refuses: refusal, **state)
  end
end
