# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/record_step_test_case"

class RecordStepIssuesTest < RecordStepTestCase
  include IssueChanges

  VARIABLES = RecordStepTestCase::VARIABLES.merge("CUTTER_ISSUES" => "true").freeze

  def test_files_an_issue_when_the_record_command_fails_and_succeeds
    @command = FakeCommand.new { "the record-command exited with 1" }

    assert_equal [0, ["Cutter can't finish the release of `v0.4.0`"]], [record, filed_titles]
  end

  def test_closes_the_issue_of_the_release_once_it_records_it
    @tracker = FakeTracker.new([IssueChanges.open(12, "release v0.4.0")])

    assert_equal [0, [12]], [record, closed_numbers]
  end

  def test_files_an_issue_when_the_record_loses_every_race
    @checkout = FakeCheckout.new(TRUNK, answers: [FakeCheckout::LOST] * 3)

    assert_equal [0, ["Cutter can't finish the release of `v0.4.0`"]], [record, filed_titles]
  end

  def test_files_nothing_for_a_push_that_failed_with_no_refusal
    # git wrote nothing a refusal would have.
    @checkout = FakeCheckout.new(TRUNK, answers: [""])
    record

    assert_empty filed_titles
  end
end
