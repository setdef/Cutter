# frozen_string_literal: true

require "test_helper"
require "yaml"

class ReleaseWorkflowSetupTest < Minitest::Test
  JOB = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__))
            .fetch("jobs").fetch("release").freeze
  STEPS = JOB.fetch("steps")
  IDS = STEPS.to_h { [it["id"], it] }.freeze
  LEFT = STEPS.find { it["name"] == "Leave the release to a later run" }.freeze

  def test_fails_no_run_for_a_branch_for_a_download_of_cutter_or_its_ruby
    branch = "${{ github.ref_type == 'branch' }}"

    assert_equal([branch, branch], IDS.values_at("cutter", "ruby").map { it.fetch("continue-on-error") })
  end

  def test_runs_cutter_only_once_both_are_there
    assert_equal(["steps.cutter.outcome == 'success'", "steps.ruby.outcome == 'success'"],
                 IDS.values_at("ruby", "release").map { it.fetch("if") })
  end

  def test_says_that_a_later_run_releases_when_either_is_missing
    assert_equal ["steps.ruby.outcome != 'success'", true],
                 [LEFT.fetch("if"), LEFT.fetch("run").include?("a later run of the release job releases")]
  end

  def test_tells_its_caller_it_published_and_recorded_nothing_when_the_release_step_didnt_run
    { "published" => "${{ steps.release.outputs.published || 'false' }}",
      "record" => "${{ steps.release.outputs.record || 'false' }}" }.each do |name, value|
      assert_equal value, JOB.fetch("outputs").fetch(name)
    end
  end
end
