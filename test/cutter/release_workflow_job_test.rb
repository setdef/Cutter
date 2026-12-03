# frozen_string_literal: true

require "test_helper"
require "yaml"

class ReleaseWorkflowJobTest < Minitest::Test
  PATH = File.expand_path("../../.github/workflows/release.yml", __dir__)
  JOB = YAML.safe_load_file(PATH).fetch("jobs").fetch("release")
  RECORD = JOB.fetch("steps").find { it["name"] == "Download the version workflow's record" }

  def test_never_cancels_a_release_in_progress
    refute JOB.fetch("concurrency").fetch("cancel-in-progress")
  end

  def test_downloads_the_record_only_for_a_run_for_a_branch_that_may_release
    assert_includes RECORD.fetch("if"), "github.ref_type == 'branch' && inputs.release-without-tag"
  end
end
