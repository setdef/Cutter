# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"
require "cutter/build_cop/refused"

class BuildCopCommandShownNamesTest < BuildCopCommandTestCase
  AGAIN = "the build cop's next run decides again from GitHub's answers"

  def test_shows_the_names_in_a_problem_as_the_text_they_are_and_leaves_the_annotation_as_it_is
    refusal = Cutter::BuildCop::Refused.new("GitHub refused the push to release/_x_<b>: declined")
    @clones = FakeClones.new(problem: refusal)

    assert_equal [1, "::error::GitHub refused the push to release/_x_<b>: declined\n",
                  "- GitHub refused the push to release/\\_x\\_\\<b\\>\\: declined"],
                 [command, out.string, summary.lines.last.chomp]
  end

  def test_shows_the_names_in_the_message_of_a_stop_as_the_text_they_are_and_leaves_the_annotation_as_it_is
    path = "/repos/acme/invoice/actions/workflows/_x_.yml/runs"
    @github = FakeCI.new(error: Cutter::GitHub::Error.new("GitHub answered 404 to GET #{path}"))

    assert_equal [0, "::warning::GitHub answered 404 to GET #{path}; #{AGAIN}\n",
                  "GitHub answered 404 to GET /repos/acme/invoice/actions/workflows/\\_x\\_.yml/runs; " \
                  "#{AGAIN}\n"], [command, out.string, summary]
  end
end
