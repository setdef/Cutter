# frozen_string_literal: true

require "test_helper"
require "support/record_step_test_case"

class RecordStepCommandTest < RecordStepTestCase
  def test_runs_the_record_command_with_the_versions_and_the_changelog
    record

    assert_equal [{ "CUTTER_VERSION" => "0.4.0", "CUTTER_PREVIOUS_VERSION" => "0.3.2",
                    "CUTTER_CHANGELOG" => "CHANGELOG.md" }], command.runs
  end

  def test_gives_no_previous_version_for_the_first_release
    @github = FakeGitHub.new(**InvoiceRepository::HELD, tags: { "v0.4.0" => InvoiceRepository::TAGGED })
    record

    assert_equal "", command.runs.first.fetch("CUTTER_PREVIOUS_VERSION")
  end

  def test_commits_what_the_record_command_changes
    @command = FakeCommand.new { checkout.write("VERSION", "#{it.fetch('CUTTER_VERSION')}\n") && nil }
    record

    assert_equal "0.4.0\n", pushed_file("VERSION")
  end

  def test_starts_the_callers_ci_workflow_on_trunk
    record

    assert_equal [FakeGitHub::Started.new("ci.yml", "trunk")], started
  end
end
