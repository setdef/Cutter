# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopRunnerlessTest < BuildCopTestCase
  BUILD = Cutter::BuildCop::RedJob.new("build (macos)", runner: false)
  PACKAGE = Cutter::BuildCop::RedJob.new("package (macos)", runner: false)

  def test_runs_the_failed_jobs_again_when_the_first_attempt_never_got_a_runner
    hold_failed_on(1, BUILD, PACKAGE)

    assert_equal ["rerun", "", "2"], outputs
  end

  def test_runs_the_failed_jobs_a_second_time_when_the_first_rerun_never_got_a_runner_either
    hold(jobs: { 2 => [BUILD, PACKAGE] })

    assert_equal ["rerun", "", "2"], outputs
  end

  def test_reports_a_run_whose_every_red_job_never_got_a_runner_in_its_last_rerun_either
    hold_stranded(BUILD, PACKAGE)

    assert_equal ["report", "", "2"], outputs
  end

  def test_says_no_commit_failed_and_a_person_is_to_run_the_jobs_again
    hold_stranded(BUILD, PACKAGE)

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. build (macos) and package (macos) never got a runner, " \
                 "which is not a failure of any commit, so the build cop reverts nothing, and it runs such a " \
                 "run's failed jobs again only until the run is 24 hours old, or has had the 50 reruns GitHub " \
                 "allows. trunk stays red until a person fixes it.",
                 decision.summary
  end

  def test_makes_no_clone
    hold_stranded(BUILD)
    decision

    assert_empty clones.made
  end

  def test_judges_a_run_with_a_job_that_ran_and_failed_by_its_commits
    hold(jobs: { 2 => [BUILD, TEST] })

    assert_equal ["revert", BROKE.sha], [decision.action, decision.commit]
  end

  def test_names_a_job_as_the_text_it_is_in_markdown
    hold_stranded(Cutter::BuildCop::RedJob.new("**build**", runner: false))

    assert_match(/failed\. \\\*\\\*build\\\*\\\* never got a runner/, decision.summary)
  end
end
