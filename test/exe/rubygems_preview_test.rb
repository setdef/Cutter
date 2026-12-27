# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "support/built_gem_file"
require "support/rubygems_run"

class RubyGemsPreviewExeTest < Minitest::Test
  FILES = { "invoice-1.2.0.gem" => BuiltGemFile.of("invoice", "1.2.0") }.freeze

  def test_says_what_it_would_publish_in_a_run_that_released_nothing
    assert_equal [0, "Cutter would publish invoice-1.2.0.gem to RubyGems.org.\n"], ended("gems")
  end

  def test_says_nothing_to_a_caller_who_gives_no_artifact
    assert_equal [0, ""], ended("")
  end

  private

  def ended(artifact)
    ArtifactFolder.open(FILES) do |path|
      given = { "CUTTER_ARTIFACT" => artifact, "CUTTER_ARTIFACT_PATH" => path }
      RubyGemsRun.run("{}", given) { it.on("GET /api/v1/versions/invoice.json", []) }.to_h.values_at(:status, :summary)
    end
  end
end
