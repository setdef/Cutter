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

  def test_stops_for_a_days_input_that_is_no_finite_number_from_above_zero_to_four_hundred
    %w[0 -1 three 1e999 -1e999 401 1e8].each do |days|
      assert_equal 1, command("CUTTER_DAYS" => days)
    end
    assert_equal "action=none\ncommit=\nrun=\n", outputs
  end

  def test_asks_github_nothing_for_such_a_days_input
    command("CUTTER_DAYS" => "1e999")

    assert_empty github.requests
  end

  def test_says_what_the_days_input_has_to_be
    command("CUTTER_DAYS" => "three")

    assert_equal "the days input is three, and it has to be a number above 0 and at most 400\n", summary
  end

  def test_gives_the_value_it_stopped_for_in_the_error_annotation
    command("CUTTER_DAYS" => "1e999")

    assert_equal "::error::the days input is 1e999, and it has to be a number above 0 and at most 400\n", out.string
  end

  def test_takes_a_days_input_of_four_hundred
    assert_equal 0, command("CUTTER_DAYS" => "400")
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

  private

  def command(...)
    # `ruby -w` warns that a number such as 1e999 is out of range, and Float
    # answers infinity all the same.
    verbose = $VERBOSE
    $VERBOSE = nil
    super
  ensure
    $VERBOSE = verbose
  end
end
