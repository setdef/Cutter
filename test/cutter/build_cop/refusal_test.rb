# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopRefusalTest < BuildCopTestCase
  def test_reports_a_merge_commit
    assert_reported(commit("merge", "Merge branch 'csv'", parents: 2), "it is a merge commit")
  end

  def test_reports_a_conventional_revert
    assert_reported(commit("revert", "revert: feat: reads CSV\n\nRefs: 1a2b3c4\n"), "it is a revert")
  end

  def test_reports_a_conventional_revert_with_a_scope
    assert_reported(commit("revert", "revert(csv)!: feat: reads CSV"), "it is a revert")
  end

  def test_reports_a_revert_as_git_writes_it
    assert_reported(commit("revert", "Revert \"feat: reads CSV\""), "it is a revert")
  end

  def test_reports_a_commit_whose_body_says_it_reverts_another
    assert_reported(commit("revert", "fix: undo CSV\n\nThis reverts commit #{PASSED.sha}.\n"), "it is a revert")
  end

  def test_reports_the_record_of_a_release
    assert_reported(commit("record", "chore: record v0.4.0 in the changelog"),
                    "it is the commit that records a release in the changelog")
  end

  def test_reverts_a_commit_whose_subject_ends_in_the_record_of_a_release
    assert_reverted(commit("mention", "fix: chore: record v0.4.0 in the changelog"))
  end

  def test_reverts_a_commit_whose_subject_goes_on_after_the_record_of_a_release
    assert_reverted(commit("mention", "chore: record v0.4.0 in the changelog again"))
  end

  private

  def assert_reverted(culprit)
    hold(trunk: [PASSED, culprit], runs: [again(2, culprit, "failure"), RUNS.last])

    assert_equal ["revert", culprit.sha], [decision.action, decision.commit]
  end

  def assert_reported(culprit, reason)
    hold(trunk: [PASSED, culprit], runs: [again(2, culprit, "failure"), RUNS.last])

    assert_equal [["report", culprit.sha, "2"], [], "**trunk**: CI run [2](#{PAGE}/2) failed. #{culprit.short} is " \
                                                    "the only commit it tested since the last passing run, and the " \
                                                    "build cop doesn't revert it: #{reason}. trunk stays red until " \
                                                    "a person fixes it."],
                 [outputs, clones.made, decision.summary]
  end
end
