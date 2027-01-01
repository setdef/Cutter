# frozen_string_literal: true

require "test_helper"
require "support/waiting_gems_test_case"

class WaitingGemsCommitsTest < WaitingGemsTestCase
  def test_takes_one_look_at_the_run_of_releases_that_share_a_commit
    github.published("invoice/v0.4.0" => [3, "sha7"], "receipt/v1.3.0" => [3, "sha7"])
    github.ran("invoice/v0.4.0", 7, steps: [])
    look

    assert_equal 1, asked.grep(%r{/jobs\?}).size
  end

  def test_runs_one_job_the_oldest_waiting_releases
    github.published("v0.5.0" => [3, "sha8"], "v0.4.0" => [4, "sha7"])
    github.ran("v0.5.0", 8)
    github.ran("v0.4.0", 7)
    look

    assert_equal ["POST #{GemReleaseAnswers::OWN}/actions/jobs/70/rerun"], reruns
  end

  def test_leaves_alone_a_release_whose_run_has_no_rubygems_job
    github.release(name: "release / release")
    look

    assert_equal [[], ""], [reruns, summary]
  end
end
