# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/version_commit_test_case"

class VersionCommitFailuresTest < VersionCommitTestCase
  include IssueChanges

  ISSUES = { "CUTTER_ISSUES" => "true" }.freeze
  REFUSED = "!\tHEAD:refs/heads/trunk\t[remote rejected] (protected branch hook declined)\n"
  RELEASE_ISSUE = "Cutter can't finish the release of `v0.4.0`"

  def test_warns_and_files_an_issue_when_github_refuses_the_push
    tip({ GEM => version("0.3.2") }, answers: [REFUSED])

    assert_equal [0, [RELEASE_ISSUE]], [run_untagged(ISSUES), filed_titles]
  end

  def test_warns_and_files_an_issue_when_a_declared_file_is_gone_from_the_tip
    tip({})
    run_untagged(ISSUES)

    assert_equal [[RELEASE_ISSUE], true], [filed_titles, annotations.include?("lib/invoice/version.rb at c0ffee0 on " \
                                                                              "trunk is not a file, so Cutter")]
  end

  def test_warns_and_files_nothing_when_git_fails_to_push
    tip({ GEM => version("0.3.2") }, answers: [""])

    assert_equal [0, []], [run_untagged(ISSUES), filed_titles]
  end

  def test_leaves_the_version_to_a_later_run_when_git_fails_to_fetch
    unfetched

    assert_equal [0, [], "::warning::git fetch failed; a later run for trunk releases what this one left\n"],
                 [run_untagged(ISSUES), filed_titles, annotations]
  end

  def test_files_an_issue_when_github_refuses_the_fetch
    unfetched("fatal: unable to access 'https://github.com/x/': The requested URL returned error: 403\n")

    assert_equal [0, ["Cutter can't release from `trunk`"]], [run_untagged(ISSUES), filed_titles]
  end
end
