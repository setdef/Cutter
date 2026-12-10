# frozen_string_literal: true

require "test_helper"
require "support/fixtures"
require "support/recorded_critic_run"
require "tasks/ruby_critic_report"

class RubyCriticReportTest < Minitest::Test
  # The fixtures end in .rb.txt so that the gate and RuboCop leave them out of
  # the project's Ruby; the test copies them in as .rb files.
  FIXTURES = Fixtures.new("rubycritic")
  # Windows ends a command line at 32,767 characters. RubyCritic runs `git log`
  # for each path, so a run over this many paths would be slow, and a recorded
  # run reads the command line the report would start instead.
  LONG_LIST = Array.new(5_000) { |index| "lib/cutter/generated/file_#{index}.rb" }.freeze

  def test_lists_a_file_below_a_and_each_smell_but_not_a_clean_file
    problems = problems_in_copies_of("clean", "complex", "smelly")

    assert_match(/complex\.rb rates B; every file must rate A/, problems)
    assert_match(/smelly\.rb:4: UtilityFunction in Smelly#double/, problems)
    refute_match(/clean\.rb/, problems)
  end

  def test_lists_a_file_that_rubycritics_parser_refuses_with_the_line_and_the_parsers_message
    problems = nil
    # RubyCritic prints the parser's refusal itself, which the report must not rely on.
    capture_subprocess_io { problems = problems_in_copies_of("clean", "unparsable") }

    assert_match(/unparsable\.rb:4: RubyCritic can't parse this file: literal contains escape sequences/, problems)
    refute_match(/clean\.rb/, problems)
  end

  def test_lists_nothing_with_no_files
    assert_empty RubyCriticReport.new([]).problems
  end

  def test_gives_rubycritic_a_command_line_that_does_not_grow_with_the_files
    run = RecordedCriticRun.new(LONG_LIST).tap(&:problems)

    assert_operator LONG_LIST.join(" ").length, :>, 32_767
    assert_operator run.command_length, :<, 1_000
    assert_equal LONG_LIST, run.listed
  end

  private

  def problems_in_copies_of(*names)
    FIXTURES.as_ruby_files(*names) do |paths|
      # RubyCritic reads each file's history with git log, which fails on a copy
      # that no repository holds. A repository of its own gives the copies an
      # empty history, as a new file has, and leaves RubyCritic's errors audible.
      system("git", "init", "--quiet", File.dirname(paths.first), exception: true)
      RubyCriticReport.new(paths).problems.join("\n")
    end
  end
end
