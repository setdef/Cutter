# frozen_string_literal: true

require "test_helper"
require "support/record_per_push_test_case"

class RecordStepPerPushTest < RecordPerPushTestCase
  STARTS = [["ci.yml", BRANCH], ["per-push.yml", BRANCH], ["ci.yml", "trunk"], ["per-push.yml", "trunk"]].freeze

  def test_starts_both_workflows_on_each_branch_it_records_on
    record

    assert_equal STARTS, starts
  end

  def test_says_that_it_started_both
    record

    assert_match(/^Recorded v1.0.1 on trunk in \h{40}, and started ci.yml there.\nStarted per-push.yml on trunk.$/,
                 summary)
  end

  def test_starts_neither_on_a_branch_that_records_the_release_already
    @trunk = FakeCheckout.new({ "CHANGELOG.md" => "## [Unreleased]\n\n## [1.0.1] - 2026-11-27\n" })
    record

    assert_equal STARTS.take(2), starts
  end

  def test_closes_the_issue_once_it_starts_the_workflow_on_that_branch
    @tracker = FakeTracker.new([IssueChanges.open(12, "release per-push trunk")])
    record

    assert_equal [12], closed_numbers
  end
end
