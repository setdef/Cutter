# frozen_string_literal: true

require "test_helper"
require "support/fake_clones"
require "support/left_behind_test_case"

class LeftToAPersonTest < LeftBehindTestCase
  FORKED = commit("forked", "chore: release v0.4.0\n\nhttps://github.com/upstream/invoice/actions/runs/5 made this " \
                            "commit.\n")

  def test_tells_a_person_when_the_revert_conflicts
    @clones = FakeClones.new(conflicts: ["CHANGELOG.md"])
    behind(GREEN, ran("cancelled"))

    assert_reported(MADE, "its revert conflicts in CHANGELOG.md: revert it yourself")
  end

  def test_leaves_a_version_that_came_out_before_the_runs_that_were_read
    behind(GREEN, tags: { "v0.4.0" => MADE.sha })

    assert_equal "none", decision.action
  end

  def test_still_reverts_the_commit_that_broke_the_branch
    hold(trunk: [FORKED, PASSED, BROKE])

    assert_equal ["revert", BROKE.sha], [decision.action, decision.commit]
  end

  def test_reverts_no_commit_that_another_repositorys_run_made
    behind(GREEN, trunk: [PASSED, BROKE, FORKED, NEXT])

    assert_reported(FORKED, "none of this repository's runs made it")
  end
end
