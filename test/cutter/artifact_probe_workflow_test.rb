# frozen_string_literal: true

require "test_helper"
require "yaml"

class ArtifactProbeWorkflowTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  JOBS = {
    "npm" => YAML.safe_load_file("#{ROOT}/.github/workflows/npm.yml").dig("jobs", "npm", "steps"),
    "pypi" => YAML.safe_load_file("#{ROOT}/pypi/action.yml").dig("runs", "steps")
  }.freeze
  PROBES = JOBS.transform_values { |steps| steps.find { it["id"] == "probe" } }.freeze

  def test_asks_by_pattern_after_a_failed_download_of_a_release
    asked = PROBES.values.map { [it["if"], it.dig("with", "name"), it.dig("with", "pattern")] }

    assert_equal [["steps.download.outcome == 'failure' && inputs.releases != '{}'", nil, "${{ inputs.artifact }}"]],
                 asked.uniq
  end

  def test_tells_cutter_the_folder_that_the_second_step_fills
    JOBS.each do |name, steps|
      told = steps.filter_map { it.dig("env", "CUTTER_ARTIFACT_PROBE_PATH") }

      assert_equal [PROBES.fetch(name).dig("with", "path")], told, name
    end
  end
end
