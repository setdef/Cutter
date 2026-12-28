# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandTroubleTest < PrepareTestCase
  SETTINGS = { ".config/cutter.yml" => "record-command: bin/man-page\n" }.freeze

  def test_puts_what_the_record_command_changes_in_the_same_commit
    held(SETTINGS)
    scene.command = FakeCommand.new { checkout.write("man/invoice.1", "0.4.0") && nil }
    prepare

    assert_equal [1, "0.4.0"], [pushed.size, made.files["man/invoice.1"]]
  end

  def test_tells_the_record_command_the_version_numbers_and_the_changelog
    held(SETTINGS)
    prepare

    assert_equal [{ "CUTTER_VERSION" => "0.4.0", "CUTTER_PREVIOUS_VERSION" => "0.3.2",
                    "CUTTER_CHANGELOG" => "CHANGELOG.md" }], scene.command.runs
  end

  def test_commits_nothing_and_succeeds_when_the_record_command_fails
    failing

    assert_equal 0, prepare
    assert_left_alone("the record-command exited with 1")
  end

  def test_files_an_issue_when_the_record_command_fails
    failing
    prepare

    assert_equal ["Cutter can't release from `trunk`"], tracker.changes.map(&:title)
  end

  private

  def failing
    held(SETTINGS)
    scene.command = FakeCommand.new { "the record-command exited with 1" }
  end
end
