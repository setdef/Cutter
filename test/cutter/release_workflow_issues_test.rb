# frozen_string_literal: true

require "test_helper"
require "yaml"

class ReleaseWorkflowIssuesTest < Minitest::Test
  STEPS = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__))
              .dig("jobs", "release", "steps").freeze

  def test_files_no_issue_from_the_release_or_the_record_step_until_filing_is_whole
    flags = STEPS.filter_map { it.dig("env", "CUTTER_ISSUES") }

    assert_equal %w[false false], flags
  end
end
