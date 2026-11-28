# frozen_string_literal: true

require "test_helper"
require "support/fixtures"
require "tasks/ruby_critic_report"

class RubyCriticReportTest < Minitest::Test
  # The fixtures end in .rb.txt so that the gate and RuboCop leave them out of
  # the project's Ruby; the test copies them in as .rb files.
  FIXTURES = Fixtures.new("rubycritic")

  def test_lists_a_file_below_a_and_each_smell_but_not_a_clean_file
    problems = problems_in_copies_of("clean", "complex", "smelly")

    assert_match(/complex\.rb rates B; every file must rate A/, problems)
    assert_match(/smelly\.rb:4: UtilityFunction in Smelly#double/, problems)
    refute_match(/clean\.rb/, problems)
  end

  def test_lists_nothing_with_no_files
    assert_empty RubyCriticReport.new([]).problems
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
