# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopHeldRevertTest < BuildCopTestCase
  FIRST = commit("reads TSV")
  REVERT = commit("revert", "revert: feat: writes CSV\n\nThis reverts commit #{BROKE.sha}.\n")
  MENTION = commit("mention", "docs: say why it writes CSV\n\nThis reverts commit #{BROKE.sha}.\n")

  def test_leaves_alone_a_branch_that_holds_a_revert_of_the_commit
    hold(trunk: [PASSED, BROKE, REVERT])

    assert_equal ["none", "", ""], outputs
  end

  def test_says_which_commit_reverts_it
    hold(trunk: [PASSED, BROKE, REVERT], runs: [ci_run(3, REVERT, nil), *RUNS])

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed, and trunk holds #{REVERT.short}, which reverts a commit " \
                 "it tested, so the build cop leaves it alone.", decision.summary
  end

  def test_leaves_alone_a_branch_that_holds_a_revert_of_any_commit_of_a_batch
    hold(trunk: [PASSED, FIRST, BROKE, commit("revert", "Revert \"x\"\n\nThis reverts commit #{FIRST.sha}.\n")])

    assert_equal "none", decision.action
  end

  def test_reverts_nothing
    hold(trunk: [PASSED, BROKE, REVERT])
    decision

    assert_empty clones.events
  end

  def test_reverts_the_commit_when_a_later_commit_only_names_it
    @clones = FakeClones.new(mentions: [MENTION.sha])
    hold(trunk: [PASSED, BROKE, MENTION])

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_asks_git_only_about_the_commit_a_later_commit_names_among_many
    broke = BROKE.sha
    many = commit("many", "revert: x\n\nThis reverts commit #{FIRST.sha}.\nThis reverts commit #{broke}.\n")
    hold(trunk: [PASSED, BROKE, many])
    decision

    assert_equal [[many.sha, broke]], clones.asked
  end
end
