# frozen_string_literal: true

require "test_helper"
require "support/fixtures"
require "tasks/ruby_critic_report"

class RubyCriticReportTest < Minitest::Test
  # The fixtures end in .rb.txt so that the gate and RuboCop leave them out of
  # the project's Ruby; the test copies them in as .rb files.
  FIXTURES = Fixtures.new("rubycritic")

  def test_lists_a_file_below_a_and_each_smell_but_not_a_clean_file
    problems = FIXTURES.as_ruby_files("clean", "complex", "smelly") do |paths|
      RubyCriticReport.new(paths).problems.join("\n")
    end

    assert_match(/complex\.rb rates B; every file must rate A/, problems)
    assert_match(/smelly\.rb:4: UtilityFunction in Smelly#double/, problems)
    refute_match(/clean\.rb/, problems)
  end

  def test_lists_nothing_with_no_files
    assert_empty RubyCriticReport.new([]).problems
  end
end
