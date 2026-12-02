# frozen_string_literal: true

require "test_helper"
require "support/per_push_command_test_case"

class BuildCopPerPushCommandTest < PerPushCommandTestCase
  def test_reads_the_runs_of_both_workflows
    command(PER_PUSH)

    assert_equal %w[ci.yml per-push.yml], github.requests.grep(FakeCI::Listed).map(&:workflow).sort
  end

  def test_reads_the_runs_of_the_ci_workflow_alone_without_the_input
    command

    assert_equal %w[ci.yml], github.requests.grep(FakeCI::Listed).map(&:workflow)
  end

  def test_shows_both_workflows_as_the_text_they_are_when_no_branch_has_a_run
    hold(pushes: { "_x_.yml" => {} })
    runs_on({})
    command("CUTTER_PER_PUSH_WORKFLOW" => "_x_.yml")

    assert_equal "No CI run of ci.yml or \\_x\\_.yml on a branch the build cop guards, trunk release/\\*, began in " \
                 "the last 3 days.\n", summary
  end

  def test_starts_both_workflows_after_a_revert
    command(PER_PUSH.merge("CUTTER_REVERT" => "true"))

    assert_equal [FakeCI::Started.new("ci.yml", "trunk"), FakeCI::Started.new("per-push.yml", "trunk")],
                 github.changes
  end
end
