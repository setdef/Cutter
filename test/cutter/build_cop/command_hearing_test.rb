# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandHearingTest < BuildCopCommandTestCase
  def initialize(name)
    super
    @asked = []
  end

  def test_says_that_a_branch_is_red
    command

    assert_equal [[true]], @asked
  end

  def test_asks_in_a_project_with_no_new_run_and_ends_as_the_worse_of_the_two
    runs_on("main" => RUNS)

    assert_equal [1, [[]]], [command, @asked]
  end

  private

  def hearing
    lambda do |turns, _step, _desk|
      @asked << turns.map(&:busy?)
      1
    end
  end
end
