# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "support/bisected_batch"

class BuildCopBisectSizesTest < BuildCopTestCase
  [2, 3, 8, 30].each do |size|
    define_method("test_finds_the_first_commit_that_fails_in_a_batch_of_#{size}") do
      suspects = Array.new(size) { commit("suspect #{it}") }
      suspects.each_index do |first_bad|
        step, tried = BisectedBatch.new(suspects, first_bad).play

        assert_equal ["revert", suspects.fetch(first_bad).sha], [step.action, step.commit], "first bad: #{first_bad}"
        assert_operator tried, :<=, Math.log2(size).ceil + 1, "first bad: #{first_bad}"
      end
    end
  end

  def test_reports_the_first_commit_of_a_batch_when_its_parent_fails_too
    suspects = Array.new(8) { commit("suspect #{it}") }
    step, = BisectedBatch.new(suspects, -1).play

    assert_equal ["report", suspects.first.sha], [step.action, step.commit]
  end
end
