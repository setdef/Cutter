# frozen_string_literal: true

require "test_helper"
require "yaml"
require "cutter/github/job_answer"

class ClientLeftJobTest < Minitest::Test
  STEP = YAML.safe_load_file(File.expand_path("../../../.github/workflows/release.yml", __dir__))
             .fetch("jobs").fetch("release").fetch("steps").last.fetch("name")

  def self.ending(conclusion)
    # Of a release job whose step STEP has this conclusion.
    steps = [{ "name" => "Release", "conclusion" => "failure" }, { "name" => STEP, "conclusion" => conclusion }]
    Cutter::GitHub::JobAnswer.new({ "id" => 9, "name" => "release / release", "conclusion" => "failure",
                                    "steps" => steps, "runner_name" => "GitHub Actions 1" }).red_job.ending
  end

  def test_takes_a_release_job_that_github_failed_for_one_with_no_verdict_on_a_commit
    assert_equal :stranded, ClientLeftJobTest.ending("failure")
  end

  def test_takes_a_release_job_that_the_commit_failed_for_a_failure
    assert_equal :failed, ClientLeftJobTest.ending("skipped")
  end
end
