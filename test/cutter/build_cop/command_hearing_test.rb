# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandHearingTest < BuildCopCommandTestCase
  REVERTS = { "CUTTER_REVERT" => "true" }.freeze
  # A branch that no run is for.
  ELSEWHERE = { **REVERTS, "CUTTER_BRANCHES" => "main" }.freeze

  def initialize(name)
    super
    @asked = []
  end

  def test_asks_nothing_without_revert
    command

    assert_empty @asked
  end

  def test_says_that_a_branch_is_red
    command(REVERTS)

    assert_equal [[true]], @asked
  end

  def test_asks_in_a_project_with_no_new_run_and_ends_as_the_worse_of_the_two
    assert_equal [1, [[]]], [command(ELSEWHERE), @asked]
  end

  private

  def hearing
    lambda do |turns, _step, _desk|
      @asked << turns.map(&:busy?)
      1
    end
  end
end
