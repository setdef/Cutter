# frozen_string_literal: true

require "shellwords"
require "stringio"
require "test_helper"
require "support/cutter_test_case"
require "cutter/command_line/flags"
require "cutter/command_line/help"
require "cutter/command_line/init"
require "cutter/command_line/lint"
require "cutter/command_line/manual"
require "cutter/command_line/program"

# clig.dev: lead with examples.
class CommandLineCommandExamplesTest < CutterTestCase
  COMMANDS = [Cutter::CommandLine::Lint.new, Cutter::CommandLine::Init.new, Cutter::CommandLine::Help::TOPIC].freeze

  # The command line of each example of each command, under its command's name.
  EXAMPLES = COMMANDS.to_h { [it.name, it.examples.keys] }.freeze

  def test_leads_the_help_of_each_command_with_its_examples
    EXAMPLES.each_key do |name|
      out = StringIO.new
      Cutter::CommandLine::Program.new({}, out, StringIO.new, StringIO.new).run(["help", name])

      assert_match(/\AExamples:\n {2}cutter #{name}\b/, out.string, name)
    end
  end

  def test_leads_the_help_of_a_command_with_its_examples_before_what_it_does
    expected = "Examples:\n  cutter boom  Answer what the test gives\n\n" \
               "cutter boom answers what the test gives.\n\nUsage:\n  cutter boom [THING...] [OPTION...]\n"

    assert_equal expected, cutter("boom", "-h")[1][/\A.*?\[OPTION\.\.\.\]\n/m]
  end

  def test_gives_each_example_as_a_command_line_of_its_command
    EXAMPLES.each do |name, lines|
      assert_empty lines.reject { it.start_with?("cutter #{name}") }, name
    end
  end

  def test_gives_only_examples_that_cutter_takes
    examples = [*EXAMPLES.values.flatten, *Cutter::CommandLine::Manual::EXAMPLES.keys]

    assert_empty(examples.select { refused?(it) })
  end

  private

  def refused?(example)
    # A redirection is the shell's, not cutter's.
    operands, options = Cutter::CommandLine::Flags.new.parse(example.split(" < ").first.shellsplit.drop(1))
    COMMANDS.find { it.name == operands.first }.taking(options)
    false
  rescue Cutter::CommandLine::Refusal
    true
  end
end
