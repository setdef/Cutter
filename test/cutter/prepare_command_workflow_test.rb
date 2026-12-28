# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandWorkflowTest < PrepareTestCase
  SETTINGS = ".config/cutter.yml"
  WORKFLOW = ".github/workflows/ci.yml"

  def test_files_an_issue_for_a_version_in_a_workflow_file
    held({ SETTINGS => "version-files: [{path: #{WORKFLOW}, before: \"VERSION: \", after: \"\"}]\n",
           WORKFLOW => "VERSION: 0.3.2\n" })

    assert_stuck("is a workflow file, which the run's token can't change")
  end

  def test_files_an_issue_when_the_record_command_changes_a_workflow_file
    held({ SETTINGS => "record-command: bin/pins\n" })
    scene.command = FakeCommand.new { checkout.write(WORKFLOW, "on: push\n") && nil }

    assert_stuck("the record-command changed #{WORKFLOW}, which the run's token can't push")
  end

  private

  def assert_stuck(why)
    assert_equal 0, prepare
    assert_left_alone(why)
    assert_equal ["Cutter can't release from `trunk`"], tracker.changes.map(&:title)
  end
end
