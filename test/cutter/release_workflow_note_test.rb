# frozen_string_literal: true

require "test_helper"
require "yaml"

class ReleaseWorkflowNoteTest < Minitest::Test
  WORKFLOW = YAML.safe_load_file(File.expand_path("../../.github/workflows/release.yml", __dir__)).freeze

  def test_ends_the_job_when_the_note_of_prepare_doesnt_download
    # Without the note, the job would pass as if there were nothing to release.
    steps = WORKFLOW.fetch("jobs").fetch("release").fetch("steps")

    refute steps.find { it["name"] == "Download what the prepare job made" }.key?("continue-on-error")
  end
end
