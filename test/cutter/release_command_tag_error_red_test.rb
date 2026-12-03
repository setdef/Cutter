# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"
require "cutter/github/error"

class ReleaseCommandTagErrorRedTest < CommandTestCase
  ISSUES = { "CUTTER_ISSUES" => "true" }.freeze
  FAILED = "GitHub answered 500 to GET /repos/acme/invoice/actions/runs/7/jobs"

  class Failing < FakeGitHub
    def initialize(error)
      # Every request for a run for a branch asks for the tags first, which
      # GitHub fails with `error`.
      super(**InvoiceRepository::HELD)
      @error = error
    end

    def tags = raise(@error)
  end

  def test_fails_as_before_with_issues_off
    fail_with(Cutter::GitHub::Error.new(FAILED, status: 500))

    assert_equal [1, []], [run_with, tracker.changes]
  end

  def test_fails_and_says_to_grant_issues_when_the_issue_can_not_be_filed
    fail_with(Cutter::GitHub::Error.new(FAILED, status: 500))
    @tracker = FakeTracker.new(failing: { file: Cutter::GitHub::Error.new("GitHub answered 403", status: 403) })

    assert_equal [1, true], [run_with(ISSUES), annotations.include?("grant issues: write")]
  end

  def test_leaves_a_run_for_a_branch_that_a_github_error_stops_red_with_no_issue
    @github = Failing.new(Cutter::GitHub::Error.new(FAILED, status: 500))
    status = run_with(ISSUES.merge("GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk"))

    assert_equal [1, []], [status, tracker.changes]
  end

  private

  def fail_with(error) = @github = FakeGitHub.new(**InvoiceRepository::HELD, jobs: PASSED, error:)
end
