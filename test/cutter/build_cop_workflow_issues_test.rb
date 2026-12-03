# frozen_string_literal: true

require "test_helper"
require "yaml"

class BuildCopWorkflowIssuesTest < Minitest::Test
  JOBS = YAML.safe_load_file(File.expand_path("../../.github/workflows/build-cop.yml", __dir__)).fetch("jobs").freeze

  def test_files_issues_from_both_jobs
    flags = JOBS.values.map { |job| job.fetch("steps").last.fetch("env").fetch("CUTTER_ISSUES") }

    assert_equal %w[true true], flags
  end
end
