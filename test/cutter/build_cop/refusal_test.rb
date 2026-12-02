# frozen_string_literal: true

require "test_helper"
require "support/refusal_test_case"

class BuildCopRefusalTest < RefusalTestCase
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

  def test_reverts_a_commit_whose_body_only_names_another_in_the_clone_it_judged_in
    mention = commit("mention", "fix: undo CSV\n\nThis reverts commit #{PASSED.sha}.\n")
    @clones = FakeClones.new(mentions: [mention.sha])
    hold(trunk: [PASSED, mention], runs: [again(2, mention, "failure"), RUNS.last])

    assert_equal ["revert", 1], [decision.action, clones.made.size]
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
end
