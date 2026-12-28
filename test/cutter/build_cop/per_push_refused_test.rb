# frozen_string_literal: true

require "test_helper"
require "support/per_push_command_test_case"

class BuildCopPerPushRefusedTest < PerPushCommandTestCase
  # The per-push workflow's run of BROKE, which changes a workflow file, is
  # red, and so is the CI workflow's of FIXED, the commit after it.
  FIXED = commit("reads YAML")

  SHA = BROKE.sha

  def initialize(name)
    super
    hold(trunk: [PASSED, BROKE, FIXED], files: { SHA => [".github/workflows/ci.yml"] },
         runs: [PerPushTestCase.again(2, FIXED, "failure"), PerPushTestCase.ci_run(1, BROKE, "success")])
    # The build cop tried BROKE, the commit before FIXED, and it passed.
    @tried = { "bisect/#{SHA}" => [PerPushTestCase.ci_run(9, BROKE, "success")] }
    @clones = FakeClones.new(refusals: [FakeClones::WORKFLOWS])
  end

  def test_takes_the_ci_step_when_github_refuses_the_per_push_revert
    assert_reverts(FIXED, 2, %i[push push])
  end

  def test_doesnt_say_that_the_branch_stays_red_when_the_ci_step_acts
    assert_equal 0, command(REVERTING)
    refute_includes summary, "stays red"
  end

  def test_leaves_the_ci_run_to_a_later_run_when_the_app_pushes_the_per_push_revert
    hold(app: true)

    assert_reverts(BROKE, 12, %i[push app_push])
  end

  def test_reports_alone_when_the_ci_workflow_has_no_run
    runs_on({})

    assert_equal [1, "action=report\ncommit=#{BROKE.sha}\nrun=12\n"], [command(REVERTING), outputs]
  end

  private

  def assert_reverts(commit, run, pushes)
    command(REVERTING)

    assert_equal ["action=revert\ncommit=#{commit.sha}\nrun=#{run}\n", pushes], [outputs, clones.events.grep(Symbol)]
  end
end
