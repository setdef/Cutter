# frozen_string_literal: true

require "support/step_environment"

module UntaggedRecord
  # The commit of Cutter that both the version job and the release job ran,
  # and what the version job recorded for the run's build of
  # acme/invoice's commit: v0.4.0.
  PIN = "c0ffee0#{'0' * 33}".freeze
  RECORD = { cutter: PIN, changelog: "CHANGELOG.md", packages: "", commit: StepEnvironment::SHA,
             tags: ["v0.4.0"] }.freeze

  def self.variables(url, record)
    # The release step of a run for trunk that releases its commit with the
    # record at `record`, and an App that the caller gave. The token and the
    # key in the environment are ones the run must not read.
    { "GITHUB_API_URL" => url, "GITHUB_SERVER_URL" => "https://github.com", "GITHUB_REF_TYPE" => "branch",
      "GITHUB_REF_NAME" => "trunk", "CUTTER_RELEASE_WITHOUT_TAG" => "true", "CUTTER_DEFAULT_BRANCH" => "trunk",
      "CUTTER_WORKFLOW_SHA" => PIN,
      "CUTTER_VERSION_RECORD" => record, "CUTTER_APP_ID" => "1234", "CUTTER_APP_PRIVATE_KEY" => "key-from-environment",
      "CUTTER_GITHUB_TOKEN" => "from-environment" }
  end
end
