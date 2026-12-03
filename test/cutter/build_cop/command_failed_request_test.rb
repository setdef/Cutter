# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandFailedRequestTest < BuildCopCommandTestCase
  AGAIN = "the build cop's next run decides again from GitHub's answers"

  def test_warns_and_succeeds_after_a_github_error_a_later_run_decides_again
    @github = FakeCI.new(error: Cutter::GitHub::Error.new("GitHub answered 502 to GET /repos/acme/invoice/runs"))

    assert_equal [0, "::warning::GitHub answered 502 to GET /repos/acme/invoice/runs; #{AGAIN}\n"],
                 [command, out.string]
  end

  def test_says_in_the_summary_what_the_next_run_does_after_a_git_failure
    @github = FakeCI.new(error: Cutter::GitFailure.new("git fetch failed"))

    assert_equal [0, "git fetch failed; #{AGAIN}\n"], [command, summary]
  end

  def test_writes_no_action_after_a_failure_a_later_run_decides_again
    @github = FakeCI.new(error: Cutter::GitFailure.new("git fetch failed"))
    command

    assert_equal "action=none\ncommit=\nrun=\n", outputs
  end
end
