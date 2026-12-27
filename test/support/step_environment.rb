# frozen_string_literal: true

require "support/artifact_folder"

class StepEnvironment
  SHA = "4f2a9c1#{'0' * 33}".freeze
  # GitHub makes the files for the outputs and the summary, empty, before a
  # step starts.
  FILES = { "artifact/invoice-0.4.0.gem" => "gem", "output" => "", "summary" => "" }.freeze

  def self.open(overrides = {})
    ArtifactFolder.open(FILES) { |folder| yield new(folder).variables.merge(overrides) }
  end

  def initialize(folder)
    @folder = folder
  end

  def variables
    { "GITHUB_EVENT_NAME" => "push", "GITHUB_REF" => "refs/tags/v0.4.0", "GITHUB_REF_TYPE" => "tag",
      "GITHUB_REF_NAME" => "v0.4.0",
      "GITHUB_SHA" => SHA, "GITHUB_REPOSITORY" => "acme/invoice", "GITHUB_RUN_ID" => "7",
      "GITHUB_OUTPUT" => path("output"), "GITHUB_STEP_SUMMARY" => path("summary"), "CUTTER_TITLE" => "Invoice",
      "CUTTER_ARTIFACT" => "release", "CUTTER_ARTIFACT_PATH" => path("artifact"), "CUTTER_CHECK_RUN_ID" => "9",
      "CUTTER_CHANGELOG" => "CHANGELOG.md", "CUTTER_PACKAGES" => "", "CUTTER_RECORD_COMMAND" => "",
      "CUTTER_RELEASE_WITHOUT_TAG" => "false", "CUTTER_DEFAULT_BRANCH" => "trunk",
      "CUTTER_VERSION_RECORD" => path("no-record.json"), "CUTTER_WORKFLOW_SHA" => "c0ffee0#{'0' * 33}",
      "CUTTER_ISSUES" => "false", "GITHUB_SERVER_URL" => "https://github.com",
      "CUTTER_WORKFLOW_REF" => "acme/invoice/.github/workflows/ci.yml@refs/heads/trunk" }
  end

  private

  def path(name) = File.join(@folder, name)
end
