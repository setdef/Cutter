# frozen_string_literal: true

require "test_helper"
require "support/waiting_gems_test_case"

class WaitingGemsTest < WaitingGemsTestCase
  SAID = "- RubyGems.org: Cutter ran the rubygems job of the run of v0.4.0 again, since RubyGems.org's limit held " \
         "gems back.\n"
  RERUN = "POST #{GemReleaseAnswers::OWN}/actions/jobs/70/rerun".freeze

  def test_runs_the_job_that_left_the_sign_again
    github.release
    look

    assert_equal [[RERUN], SAID], [reruns, summary]
  end

  def test_leaves_alone_a_job_that_skipped_the_step
    github.release(steps: [{ **GemReleaseAnswers::WAITS, "conclusion" => "skipped" }])
    look

    assert_equal [[], ""], [reruns, summary]
  end

  def test_waits_for_an_hour_after_the_jobs_last_start
    github.release(started_at: GemReleaseAnswers.ago(0.5))
    look

    assert_empty reruns
  end

  def test_waits_for_a_job_that_goes_on
    github.release(conclusion: nil)
    look

    assert_empty reruns
  end

  def test_waits_while_another_run_goes_on
    github.release
    github.goes_on
    look

    assert_empty reruns
  end

  def test_asks_nothing_while_a_branch_has_a_step_to_take
    github.release
    look(BUSY)

    assert_empty asked
  end
end
