# frozen_string_literal: true

require "test_helper"
require "support/cutter_test_case"

# clig.dev: concise help has one or two example invocations.
class CommandLineHelpExamplesTest < CutterTestCase
  def test_gives_two_examples_in_its_brief_help
    lines = cutter.last[/^Examples:\n((?: {2}.*\n)+)/, 1].lines

    assert_equal [2, true], [lines.size, lines.all? { it.start_with?("  cutter lint", "  cutter init") }]
  end

  def test_gives_the_examples_of_its_brief_help_before_the_commands
    err = cutter.last

    assert_operator err.index("Examples:"), :<, err.index("Commands:")
  end

  def test_says_what_each_example_does
    assert_match(/^  cutter lint +Check a project's settings and changelog\n/, cutter.last)
  end

  def test_gives_every_example_in_its_full_help
    assert_match(/^  cutter lint --format github +Annotate each problem in GitHub Actions\n/, cutter("help")[1])
  end
end
