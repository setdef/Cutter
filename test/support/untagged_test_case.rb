# frozen_string_literal: true

require "json"
require "tmpdir"
require "support/command_test_case"

# A run for trunk at acme/invoice's commit 4f2a9c1, which no tag points at
# yet, and whose changelog calls for v0.4.0, with releases without a tag
# turned on, and the version workflow's record of the run.
class UntaggedTestCase < CommandTestCase
  PIN = "c0ffee0#{'0' * 33}".freeze
  HELD = InvoiceRepository::HELD.merge(tags: { "v0.3.2" => InvoiceRepository::RELEASED }).freeze
  TRUNK = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk", "CUTTER_RELEASE_WITHOUT_TAG" => "true",
            "CUTTER_WORKFLOW_SHA" => PIN }.freeze
  # What the version workflow records when it ran as the release job does.
  RECORD = { cutter: PIN, changelog: "CHANGELOG.md", packages: "", commit: SHA, tags: ["v0.4.0"] }.freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(**HELD, jobs: PASSED)
  end

  private

  def held(**state) = @github = FakeGitHub.new(**HELD, jobs: PASSED, **state)

  # Runs for trunk with the version workflow's record, which `record` changes,
  # or replaces when it is text, or none when it is nil.
  def run_untagged(overrides = {}, record: {})
    Dir.mktmpdir do |folder|
      path = File.join(folder, "version.json")
      File.write(path, record.is_a?(String) ? record : JSON.generate(RECORD.merge(record))) if record
      run_with(TRUNK.merge("CUTTER_VERSION_RECORD" => path, **overrides))
    end
  end
end
