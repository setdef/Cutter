# frozen_string_literal: true

require "test_helper"
require "support/refusal_test_case"

class BuildCopRefusalTest < RefusalTestCase
  POSSIBLE_REVERT = "it may be a revert, since its message has a line `This reverts commit SHA.`"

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

  def test_reports_a_commit_whose_body_names_a_commit_the_run_didnt_test_and_asks_git_nothing
    assert_reported(commit("named", "fix: undo CSV\n\nThis reverts commit #{PASSED.sha}.\n"), POSSIBLE_REVERT)

    assert_empty clones.made
  end

  def test_reports_a_commit_whose_body_has_many_such_lines_and_asks_git_nothing
    lines = "This reverts commit #{PASSED.sha}.\nThis reverts commit #{'e' * 40}.\n"

    assert_reported(commit("many", "fix: undo CSV\n\n#{lines}"), POSSIBLE_REVERT)

    assert_empty clones.asked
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
