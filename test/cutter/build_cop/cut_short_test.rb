# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopCutShortTest < BuildCopTestCase
  CANCELED = Cutter::BuildCop::RedJob.new("lint", :canceled)
  RUNNERLESS = Cutter::BuildCop::RedJob.new("build", :stranded)

  def test_runs_a_run_again_whose_rerun_shows_only_jobs_that_were_canceled
    hold_failed_on(2, CANCELED)

    assert_equal ["rerun", "", "2"], outputs
  end

  def test_reports_a_run_whose_last_rerun_shows_only_jobs_that_were_canceled
    hold_failed_on(3, CANCELED, RUNNERLESS)

    assert_equal [["report", "", "2"], []], [outputs, clones.made]
  end

  def test_writes_only_the_jobs_that_failed_in_a_reverts_message
    hold_failed_on(2, TEST, CANCELED, RUNNERLESS)
    decision

    assert_equal "Failed jobs, in #{PAGE}/2:\n\n- test\n", clones.events.first.last[/Failed jobs.*\z/m]
  end
end
