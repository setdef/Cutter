# frozen_string_literal: true

require "json"
require "tmpdir"
require "support/command_test_case"

class UntaggedTestCase < CommandTestCase
  # A run for trunk at acme/invoice's commit 4f2a9c1, which no tag points at
  # yet, and whose changelog calls for v0.4.0, with releases without a tag
  # turned on, and the version workflow's record of the run.
  PIN = "c0ffee0#{'0' * 33}".freeze
  HELD = InvoiceRepository::HELD.merge(tags: { "v0.3.2" => InvoiceRepository::RELEASED }).freeze
  TRUNK = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk", "CUTTER_RELEASE_WITHOUT_TAG" => "true",
            "CUTTER_DEFAULT_BRANCH" => "trunk", "CUTTER_WORKFLOW_SHA" => PIN }.freeze
  # What the version workflow records when it ran as the release job does.
  RECORD = { cutter: PIN, changelog: "CHANGELOG.md", packages: "", commit: SHA, tags: ["v0.4.0"] }.freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(**HELD, jobs: PASSED)
  end

  private

  def held(**state) = @github = FakeGitHub.new(**HELD, jobs: PASSED, **state)

  def run_untagged(overrides = {}, record: {})
    # Runs for trunk with the version workflow's record, which `record`
    # changes, or replaces when it is text, or none when it is nil.
    Dir.mktmpdir do |folder|
      path = File.join(folder, "version.json")
      File.write(path, record.is_a?(String) ? record : JSON.generate(RECORD.merge(record))) if record
      run_with(TRUNK.merge("CUTTER_VERSION_RECORD" => path, **overrides))
    end
  end

  def assert_released_nothing_and_warns(message)
    assert_equal [[], [], "::warning::#{message}\n"], [github.created, github.published, annotations]
    assert_includes summary, "#{message}\n"
  end

  def assert_released_nothing_and_notes(message)
    assert_equal [[], []], [github.created, github.published]
    assert_includes annotations, "::notice::#{message}\n"
  end
end
