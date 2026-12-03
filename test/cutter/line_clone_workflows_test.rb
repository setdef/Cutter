# frozen_string_literal: true

require "test_helper"
require "support/line_carry_test_case"

class LineCloneWorkflowsTest < LineCarryTestCase
  def test_tells_that_a_carried_fix_changes_a_workflow_file
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, ROUNDS, RELEASED), ".github/workflows/ci.yml" => "on: push\n" },
               "fix: run CI on each push")

    assert_predicate self, :changed?
  end

  def test_tells_that_a_carried_fix_changes_no_workflow_file
    push_fix

    refute_predicate self, :changed?
  end

  private

  def changed?
    line = clone
    since = server.tip("release/1.0")
    line.fixes(release("1.1.0")).each { line.carry(it) }
    line.workflows_changed?(since)
  end
end
