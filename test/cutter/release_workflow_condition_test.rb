# frozen_string_literal: true

require "test_helper"
require "yaml"

class ReleaseWorkflowConditionTest < Minitest::Test
  JOB = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__))
            .fetch("jobs").fetch("release").freeze
  # What holds of a run for any branch that the settings file may name, which
  # GitHub can't read before the job starts.
  MAY_RELEASE = "inputs.release-without-tag && github.event_name != 'pull_request' && " \
                "!startsWith(github.ref_name, 'bisect/')"

  def test_puts_a_run_that_may_release_its_branch_in_the_one_group_of_releases
    assert_equal "${{ (github.ref_type == 'tag' || #{MAY_RELEASE}) && 'cutter-release' || " \
                 "format('cutter-branch-{0}', github.run_id) }}", JOB.fetch("concurrency").fetch("group")
  end

  def test_downloads_the_artifact_in_a_run_that_may_release
    assert_equal "(github.ref_type == 'tag' || #{MAY_RELEASE}) && inputs.artifact != ''",
                 condition("Download the artifact")
  end

  def test_downloads_the_version_workflows_record_in_a_run_for_a_branch_that_may_release
    assert_equal "github.ref_type == 'branch' && #{MAY_RELEASE}",
                 condition("Download the version workflow's record")
  end

  private

  def condition(name) = JOB.fetch("steps").find { it["name"] == name }.fetch("if")
end
