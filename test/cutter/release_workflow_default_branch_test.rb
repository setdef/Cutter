# frozen_string_literal: true

require "test_helper"
require "yaml"

class ReleaseWorkflowDefaultBranchTest < Minitest::Test
  FOLDER = File.expand_path("../../.github/workflows", __dir__)
  STEPS = %w[release.yml version.yml].flat_map { YAML.safe_load_file(File.join(FOLDER, it)).fetch("jobs").values }
                                     .flat_map { it.fetch("steps") }.freeze
  # The scripts that read the settings.
  READS = %r{cutter/exe/(?:release|record|carry|version)\z}

  def test_hands_the_default_branchs_name_from_the_event_to_each_step_that_reads_the_settings
    handed = STEPS.select { READS.match?(it["run"].to_s) }.map { it.fetch("env")["CUTTER_DEFAULT_BRANCH"] }

    assert_equal ["${{ github.event.repository.default_branch }}"] * 4, handed
  end
end
