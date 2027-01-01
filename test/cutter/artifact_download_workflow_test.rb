# frozen_string_literal: true

require "test_helper"
require "yaml"

class ArtifactDownloadWorkflowTest < Minitest::Test
  # A download that fails partway leaves files behind, so each job or action that
  # goes on past a failed download of an artifact has to tell Cutter how it ended.
  ROOT = File.expand_path("../..", __dir__)

  def self.steps_of(path)
    parsed = YAML.safe_load_file(path)
    parsed.key?("jobs") ? parsed.fetch("jobs").values.map { it.fetch("steps", []) } : [parsed.dig("runs", "steps")]
  end

  def self.excused?(step)
    step["uses"].to_s.start_with?("actions/download-artifact@") && step.key?("continue-on-error")
  end

  def self.outcomes_of(steps) = steps.select { excused?(it) }.map { "${{ steps.#{it['id']}.outcome }}" }

  def self.told_by(steps)
    steps.flat_map { it.fetch("env", {}).values_at("CUTTER_ARTIFACT_DOWNLOAD", "CUTTER_ARTIFACT_PROBE").compact }
  end

  FILES = Dir.glob(["#{ROOT}/.github/workflows/*.yml", "#{ROOT}/*/action.yml"])
  # The steps of each job that downloads an artifact and goes on if that fails.
  JOBS = FILES.flat_map { steps_of(it) }.select { |steps| steps.any? { excused?(it) } }.freeze

  def test_finds_the_downloads_that_a_job_goes_on_past
    assert_equal 6, JOBS.size
  end

  def test_gives_cutter_the_outcome_of_each_such_download
    kind = self.class

    JOBS.each { assert_equal kind.outcomes_of(it), kind.told_by(it) }
  end
end
