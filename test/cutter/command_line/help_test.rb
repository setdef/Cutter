# frozen_string_literal: true

require "test_helper"
require "support/cutter_test_case"

class CommandLineHelpTest < CutterTestCase
  def test_shows_its_help_on_standard_output_for_help
    status, out, err = cutter("--help")

    assert_equal [0, ""], [status, err]
    assert_includes out, "Usage:\n  cutter COMMAND [OPTION...]\n"
  end

  def test_shows_its_help_for_h_after_words_it_would_refuse
    # clig.dev: "you should be able to add -h to the end of anything and it
    # should show help."
    status, out, err = cutter("--bogus", "-h")

    assert_equal [0, ""], [status, err]
    assert_includes out, "Options:\n"
  end

  def test_shows_its_help_for_the_help_command
    assert_equal cutter("--help"), cutter("help")
  end

  def test_lists_each_command_with_its_usage
    assert_includes cutter("help")[1],
                    "  boom [THING...]  Answer what the test gives\n  help [COMMAND]   Show this help"
  end

  def test_lists_each_option
    assert_includes cutter("help")[1], "--version"
  end

  def test_says_where_to_report_a_problem
    # GitHub Issues are open to the project's collaborators only.
    assert_includes cutter("help")[1], "Ask questions and report problems on the Cutter forum:\n  " \
                                       "https://forum.setdef.com/c/cutter\n"
  end

  def test_sends_no_one_to_github_issues
    refute_includes cutter("help")[1], "/issues"
  end

  def test_lists_the_status_of_a_reader_that_closed_the_pipe
    assert_includes cutter("help")[1], "  141  The reader of standard output stopped reading, as head does\n"
  end

  def test_gives_two_examples_in_its_brief_help
    # clig.dev: concise help has one or two example invocations.
    examples = cutter.last[/^Examples:\n((?: {2}.*\n)+)/, 1]

    assert_equal [2, true],
                 [examples.lines.size, examples.lines.all? { it.start_with?("  cutter lint", "  cutter init") }]
  end

  def test_gives_the_examples_of_its_brief_help_before_the_commands
    err = cutter.last

    assert_operator err.index("Examples:"), :<, err.index("Commands:")
  end

  def test_says_what_each_example_does
    assert_match(/^  cutter lint +Check a project's settings and changelog\n/, cutter.last)
  end

  def test_gives_every_example_in_its_full_help
    assert_match(/^  cutter lint --format github +Annotate each problem in GitHub Actions\n/,
                 cutter("help")[1])
  end

  def test_shows_its_help_for_h_among_other_short_options
    status, out, = cutter("-hh")

    assert_equal 0, status
    assert_includes out, "Commands:\n"
  end

  def test_shows_its_help_for_h_after_a_word_that_is_no_command
    assert_includes cutter("bogus", "-hh")[1], "Commands:\n"
  end

  def test_shows_brief_help_on_standard_error_and_fails_with_no_command
    status, out, err = cutter

    assert_equal [2, ""], [status, out]
    assert_includes err, "Run cutter --help for every option."
  end

  def test_shows_brief_help_for_options_with_no_command
    assert_equal 2, cutter("--debug").first
  end
end
