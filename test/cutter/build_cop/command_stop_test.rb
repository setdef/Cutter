# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandStopTest < BuildCopCommandTestCase
  class Tokenless < FakeCI
    def problem = "no token"
  end

  def test_stops_without_a_token_and_asks_nothing
    @github = Tokenless.new

    assert_equal [1, "::error::the build cop got no GitHub token on standard input\n", []],
                 [command, out.string, github.requests]
  end

  def test_stops_for_a_days_input_that_is_no_number_above_zero
    %w[0 -1 three].each do |days|
      assert_equal 1, command("CUTTER_DAYS" => days)
    end
    assert_equal "action=none\ncommit=\nrun=\n", outputs
  end

  def test_says_what_the_days_input_has_to_be
    command("CUTTER_DAYS" => "three")

    assert_equal "the days input is three, and it has to be a number above 0\n", summary
  end

  def test_stops_after_a_github_error_and_says_a_rerun_helps
    @github = FakeCI.new(error: Cutter::GitHub::Error.new("GitHub answered 502 to GET /repos/acme/invoice/runs"))

    assert_equal [1, "::error::GitHub answered 502 to GET /repos/acme/invoice/runs; run the build cop again\n"],
                 [command, out.string]
  end

  def test_stops_after_a_git_failure_and_says_a_rerun_helps
    @github = FakeCI.new(error: Cutter::GitFailure.new("git fetch failed"))

    assert_equal [1, "git fetch failed; run the build cop again\n"], [command, summary]
  end
end
