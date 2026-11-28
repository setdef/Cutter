# frozen_string_literal: true

require "support/artifact_folder"

# The variables GitHub Actions and release.yml set for the release step, for
# a run for the tag v0.4.0 of acme/invoice whose artifact `release` holds one
# gem, with files for the step's outputs and summary in a temporary folder.
class StepEnvironment
  SHA = "4f2a9c1#{'0' * 33}".freeze
  # GitHub makes the files for the outputs and the summary, empty, before a
  # step starts.
  FILES = { "artifact/invoice-0.4.0.gem" => "gem", "output" => "", "summary" => "" }.freeze

  # Yields the variables, with `overrides` in place of the usual ones.
  def self.open(overrides = {})
    ArtifactFolder.open(FILES) { |folder| yield new(folder).variables.merge(overrides) }
  end

  def initialize(folder)
    @folder = folder
  end

  def variables
    { "GITHUB_EVENT_NAME" => "push", "GITHUB_REF_TYPE" => "tag", "GITHUB_REF_NAME" => "v0.4.0",
      "GITHUB_SHA" => SHA, "GITHUB_REPOSITORY" => "acme/invoice", "GITHUB_RUN_ID" => "7",
      "GITHUB_OUTPUT" => path("output"), "GITHUB_STEP_SUMMARY" => path("summary"), "CUTTER_TITLE" => "Invoice",
      "CUTTER_ARTIFACT" => "release", "CUTTER_ARTIFACT_PATH" => path("artifact"), "CUTTER_CHECK_RUN_ID" => "9",
      "CUTTER_CHANGELOG" => "CHANGELOG.md" }
  end

  private

  def path(name) = File.join(@folder, name)
end
