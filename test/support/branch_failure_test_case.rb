# frozen_string_literal: true

require "cutter/github/error"
require "support/issue_changes"
require "support/untagged_test_case"

class BranchFailureTestCase < UntaggedTestCase
  # A run for trunk that would release v0.4.0, one of whose requests GitHub
  # fails.
  include IssueChanges

  ISSUES = { "CUTTER_ISSUES" => "true" }.freeze
  FAILED = "GitHub answered 500 to GET /x"
  LATER = "; a later run for trunk releases what this one left"
  RELEASE_ISSUE = "Cutter can't finish the release of `v0.4.0`"
  BRANCH_ISSUE = "Cutter can't release from `trunk`"

  private

  def fail_on(request, status = 500)
    # GitHub answers every `request` with `status`.
    error = Cutter::GitHub::Error.answered("GET /x", status)
    github.define_singleton_method(request) { |*, **| raise(error) }
  end
end
