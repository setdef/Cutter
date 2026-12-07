# frozen_string_literal: true

require "test_helper"
require "support/refusal_test_case"

class BuildCopVersionCommitRefusalTest < RefusalTestCase
  REASON = "it is the commit that writes a version into the version files, and a person puts the cause right, " \
           "in the version-files declarations or in what the version broke"

  def test_reports_the_version_commit_of_a_project
    assert_reported(commit("version", "chore: write v0.4.0 into the version files"), REASON)
  end

  def test_reports_the_version_commit_of_one_package
    assert_reported(commit("version", "chore: write invoice/v0.4.0 into the version files"), REASON)
  end

  def test_reports_the_version_commit_of_several_packages
    assert_reported(commit("version", "chore: write invoice/v0.4.0, receipt/v1.3.0 into the version files"), REASON)
  end

  def test_reverts_a_commit_whose_subject_only_ends_in_a_version_commits
    assert_reverted(commit("mention", "fix: chore: write v0.4.0 into the version files"))
  end

  def test_reverts_a_commit_whose_subject_goes_on_after_a_version_commits
    assert_reverted(commit("mention", "chore: write v0.4.0 into the version files again"))
  end

  def test_reverts_a_commit_that_writes_something_that_is_no_tag
    assert_reverted(commit("mention", "chore: write the docs into the version files"))
  end
end
