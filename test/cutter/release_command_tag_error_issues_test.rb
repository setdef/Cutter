# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"
require "support/issue_changes"
require "cutter/github/error"

class ReleaseCommandTagErrorIssuesTest < CommandTestCase
  include IssueChanges

  ISSUES = { "CUTTER_ISSUES" => "true" }.freeze
  FAILED = "GitHub answered 500 to GET /repos/acme/invoice/actions/runs/7/jobs"
  TITLE = "Cutter can't finish the release of `v0.4.0`"

  def self.failing(status = 500) = Cutter::GitHub::Error.new(FAILED, status:)

  def test_files_the_release_issue_for_a_tag_that_a_github_error_stops_and_succeeds
    assert_equal [0, [TITLE]], [run_for(self.class.failing), filed_titles]
  end

  def test_files_it_whether_or_not_a_later_run_would_meet_the_error_again
    errors = [500, 403, 429].map { self.class.failing(it) } + [Cutter::GitHub::Limited.new(FAILED, status: 403),
                                                               Cutter::GitHub::Unanswered.new("GET /x failed")]

    assert_equal([[TITLE]] * 5, errors.map { |error| run_for(error) && filed_titles })
  end

  def test_updates_the_open_issue_of_the_release_instead_of_filing_another
    open = FakeTracker.new([IssueChanges.open(12, "release v0.4.0")])
    run_for(self.class.failing, open)

    assert_equal [[], [12]], [filed_titles, tracker.changes.grep(FakeTracker::Edited).map(&:number)]
  end

  private

  def run_for(error, issues = FakeTracker.new)
    # One run, with the issues of the repository as `issues` has them.
    @github = FakeGitHub.new(**InvoiceRepository::HELD, jobs: PASSED, error:)
    @tracker = issues
    run_with(ISSUES)
  end
end
