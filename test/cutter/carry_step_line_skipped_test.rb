# frozen_string_literal: true

require "test_helper"
require "support/carry_step_test_case"

class CarryStepLineSkippedTest < CarryStepTestCase
  def test_carries_onto_its_own_line_in_a_run_that_skipped_a_job
    hold(jobs: [Cutter::Job.new(9, "release", nil), Cutter::Job.new(3, "test", "success"),
                Cutter::Job.new(4, "build", "skipped")])

    assert_equal [0, "Carried 1111111 onto release/1.0 in ccccccc, and started ci.yml there.\n"], line_run
  end
end
