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
                 [command("CUTTER_REVERT" => "true"), out.string, summary.lines.last.chomp]
  end

  def test_shows_the_names_in_the_message_of_a_stop_as_the_text_they_are_and_leaves_the_annotation_as_it_is
    path = "/repos/acme/invoice/actions/workflows/_x_.yml/runs"
    @github = FakeCI.new(error: Cutter::GitHub::Error.new("GitHub answered 404 to GET #{path}"))

    assert_equal [0, "::warning::GitHub answered 404 to GET #{path}; #{AGAIN}\n",
                  "GitHub answered 404 to GET /repos/acme/invoice/actions/workflows/\\_x\\_.yml/runs; " \
                  "#{AGAIN}\n"], [command, out.string, summary]
  end

  def test_shows_the_workflow_and_the_branches_it_guards_as_the_text_they_are
    command("CUTTER_CI_WORKFLOW" => "_x_.yml", "CUTTER_BRANCHES" => "*a* b")

    assert_equal "No CI run of \\_x\\_.yml on a branch the build cop guards, \\*a\\* b, began in the last 3 days.\n",
                 summary
  end

  def test_keeps_the_days_input_on_one_line_in_the_sentence_for_a_run_with_nothing_to_read
    command("CUTTER_BRANCHES" => "none", "CUTTER_DAYS" => "3\n\n\n")

    assert_equal "No CI run of ci.yml on a branch the build cop guards, none, began in the last 3 days.\n", summary
  end
end
