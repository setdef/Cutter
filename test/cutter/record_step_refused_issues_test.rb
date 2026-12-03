# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/record_step_test_case"

class RecordStepRefusedIssuesTest < RecordStepTestCase
  include IssueChanges

  VARIABLES = RecordStepTestCase::VARIABLES.merge("CUTTER_ISSUES" => "true").freeze
  REFUSED = "GitHub answered 403 to GET /repos/acme/invoice/contents/CHANGELOG.md"
  LATER = "#{REFUSED}; a later run of the release job records it".freeze

  class Refusing < FakeGitHub
    def initialize(error)
      # GitHub answers a request of the record step, before its commit, with
      # `error`.
      super(**InvoiceRepository::HELD)
      @error = error
    end

    def file(*) = raise(@error)
  end

  def test_files_an_issue_when_github_refuses_a_request_with_a_4xx_that_asking_again_doesnt_change
    status = refuse(Cutter::GitHub::Error.new(REFUSED, status: 403))

    assert_equal [0, ["Cutter can't finish the release of `v0.4.0`"]], [status, filed_titles]
  end

  def test_files_nothing_when_github_fails_with_a_5xx_or_no_answer
    errors = [Cutter::GitHub::Error.new(REFUSED, status: 502), Cutter::GitHub::Unanswered.new(REFUSED)]

    assert_equal([[]] * 2, errors.map { refuse(it) && filed_titles })
  end

  def test_files_nothing_when_a_rate_limit_or_a_request_to_try_again_stops_the_record
    errors = [Cutter::GitHub::Limited.new(REFUSED, status: 403), Cutter::GitHub::Error.new(REFUSED, status: 429),
              Cutter::GitHub::Error.new(REFUSED, status: 408)]

    assert_equal([[]] * 3, errors.map { refuse(it) && filed_titles })
  end

  def test_says_a_later_run_records_it_only_when_a_later_run_may_not_meet_the_cause_again
    errors = [Cutter::GitHub::Error.new(REFUSED, status: 403), Cutter::GitHub::Error.new(REFUSED, status: 502)]

    assert_equal(["#{REFUSED}\n", "#{LATER}\n"], errors.map { refuse(it) && summary.lines.first })
  end

  private

  def refuse(error)
    # One run for each error, with a tracker of its own.
    @github = Refusing.new(error)
    @tracker = FakeTracker.new
    record
  end
end
