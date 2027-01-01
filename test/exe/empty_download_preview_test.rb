# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "support/homebrew_run"
require "support/npm_run"
require "support/pypi_run"
require "support/rubygems_run"

class EmptyDownloadPreviewTest < Minitest::Test
  def self.given(artifact)
    ArtifactFolder.open({}) do |empty|
      yield({ "CUTTER_RELEASES" => "{}", "CUTTER_ARTIFACT" => artifact, "CUTTER_ARTIFACT_PATH" => empty,
              "CUTTER_ARTIFACT_DOWNLOAD" => "failure" })
    end
  end

  def test_gives_both_causes_for_npm
    assert_both_causes("npm-packages") { NpmRun.run(it).output }
  end

  def test_gives_both_causes_for_pypi
    assert_both_causes("wheels") { PyPIRun.run(it).output }
  end

  def test_gives_both_causes_for_rubygems
    assert_both_causes("gems") { RubyGemsRun.run("{}", it).summary }
  end

  def test_gives_both_causes_for_homebrew
    assert_both_causes("release") { HomebrewRun.run(it).summary }
  end

  private

  def assert_both_causes(artifact)
    said = self.class.given(artifact) { yield it }

    assert_includes said, "the artifact #{artifact} could not be downloaded from this run, or this run didn't " \
                          "upload it"
  end
end
