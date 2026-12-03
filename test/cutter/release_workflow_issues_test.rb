# frozen_string_literal: true

require "test_helper"
require "yaml"

class ReleaseWorkflowIssuesTest < Minitest::Test
  JOB = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__))
            .dig("jobs", "release").freeze

  def test_files_issues_from_the_release_the_record_and_the_carry_step
    flags = JOB.fetch("steps").filter_map { it.dig("env", "CUTTER_ISSUES") }

    assert_equal %w[true true true], flags
  end

  def test_asks_for_issues_write_to_file_them
    assert_equal({ "contents" => "write", "actions" => "write", "issues" => "write" }, JOB.fetch("permissions"))
  end

  def test_cutters_own_ci_grants_the_release_job_what_it_asks_for
    ci = YAML.safe_load_file(File.expand_path("../../.github/workflows/ci.yml", __dir__))

    assert_equal JOB.fetch("permissions"), ci.dig("jobs", "release", "permissions")
  end
end
