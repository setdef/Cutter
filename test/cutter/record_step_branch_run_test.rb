# frozen_string_literal: true

require "test_helper"
require "support/later_commit"
require "support/record_step_test_case"

class RecordStepBranchRunTest < RecordStepTestCase
  # A run for trunk records the release that its release step found
  # published and unrecorded, not the commit it tests.
  VARIABLES = RecordStepTestCase::VARIABLES.merge(
    LaterCommit::TRUNK, "CUTTER_RECORD_TAG" => "v0.4.0", "CUTTER_RECORD_COMMIT" => InvoiceRepository::TAGGED,
                        "CUTTER_WORKFLOW_REF" => "acme/invoice/.github/workflows/ci.yml@refs/heads/trunk"
  ).freeze

  def test_records_the_release_its_release_step_found
    assert_equal [0, ["chore: record v0.4.0 in the changelog"]], [record, pushed.map(&:message)]
  end

  def test_dates_the_entries_of_the_releases_commit
    record

    assert pushed_file("CHANGELOG.md").start_with?("## [Unreleased]\n\n## [0.4.0] - 2026-11-27\n\n### Added\n")
  end

  def test_starts_ci_on_trunk
    record

    assert_equal [FakeGitHub::Started.new("ci.yml", "trunk")], started
  end
end
