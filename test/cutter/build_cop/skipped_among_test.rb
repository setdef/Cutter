# frozen_string_literal: true

require "test_helper"
require "support/skipped_test_case"

class BuildCopSkippedAmongTest < SkippedTestCase
  def initialize(name)
    super
    # `lint` failed on BROKE too, after it passed on THIRD, where GitHub skipped
    # `test`.
    hold_jobs(2 => [LINT, TEST])
  end

  def test_reverts_the_commit_for_the_job_it_broke
    passing(THIRD)

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_lists_only_that_job_in_the_reverts_message
    passing(THIRD)
    decision

    assert clones.events.first.last.end_with?("\n\n- lint\n")
  end

  def test_goes_on_to_the_skipped_job_when_the_other_isnt_the_commits
    lint_failing_everywhere

    assert_tries(SECOND)
  end

  def test_reports_the_first_and_names_a_job_it_never_saw_pass
    lint_failing_everywhere
    never_ran

    assert_equal "report", decision.action
    assert_match(/fails lint too .* The build cop has never seen its job test pass in the runs it read, .* for it\.\z/,
                 decision.summary)
  end

  def test_reports_only_the_first_when_a_step_for_each_leaves_the_branch_to_a_person
    lint_failing_everywhere
    without_test(SECOND, [1, "success"])

    assert_match(/\A(?!.*didn't run).*fails lint too/, decision.summary)
  end

  private

  def lint_failing_everywhere
    tried_with(THIRD, [2, "failure"], [Cutter::BuildCop::RedJob.new("lint", :failed, BuildCopClock::LATELY)])
  end
end
