# frozen_string_literal: true

require "test_helper"
require "json"
require "support/artifact_folder"
require "support/npm_run"
require "support/pypi_run"

class UnarrivedReleaseTest < Minitest::Test
  # One package of several, which needn't be one of the channel's, so an
  # artifact without its files gets a notice and no issue.
  RELEASES = JSON.generate({ "invoice/" => { "tag" => "invoice/v0.4.0" } })

  def self.given(probe)
    ArtifactFolder.open({}) do |empty|
      yield({ "CUTTER_RELEASES" => RELEASES, "CUTTER_ARTIFACT_DOWNLOAD" => "failure", "CUTTER_ARTIFACT_PATH" => empty,
              "CUTTER_ARTIFACT_PROBE" => probe, "CUTTER_ARTIFACT_PROBE_PATH" => empty })
    end
  end

  def test_says_that_the_download_failed_for_npm_when_nothing_arrived
    said = self.class.given("failure") { NpmRun.run(it).out }

    assert_includes said, "::warning::Cutter can't publish invoice/v0.4.0 to npm: the artifact npm-packages could " \
                          "not be downloaded from this run"
  end

  def test_says_that_the_download_failed_for_pypi_when_nothing_arrived
    said = self.class.given("failure") { PyPIRun.run(it).out }

    assert_includes said, "::warning::Cutter can't publish invoice/v0.4.0 to PyPI: the artifact wheels could not be " \
                          "downloaded from this run"
  end

  def test_says_what_it_did_of_npm_for_an_artifact_that_the_run_didnt_upload
    said = self.class.given("success") { NpmRun.run(it).out }

    assert_includes said, "::notice::the artifact npm-packages holds no .tgz file of invoice/v0.4.0"
  end
end
