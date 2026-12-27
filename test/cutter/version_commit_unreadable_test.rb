# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/version_commit_test_case"

class VersionCommitUnreadableTest < VersionCommitTestCase
  include IssueChanges

  RELEASE_ISSUE = "Cutter can't finish the release of `v0.4.0`"

  def test_stops_for_a_file_whose_version_it_cannot_read_and_files_an_issue
    unreadable

    assert_equal [0, [RELEASE_ISSUE], 0], [run_untagged({ "CUTTER_ISSUES" => "true" }), filed_titles, checkout.fetches]
  end

  def test_says_which_file_states_a_version_it_cannot_read
    unreadable
    run_untagged

    assert_released_nothing_and_warns(said("1.0.0-rc.1"))
  end

  def test_says_a_version_with_a_leading_zero_is_one_it_cannot_read
    unreadable("1.02.0")
    run_untagged

    assert_released_nothing_and_warns(said("1.02.0"))
  end

  private

  def said(stated)
    "the version files at 4f2a9c1 don't all state 0.4.0: lib/invoice/version.rb states #{stated}, and Cutter reads a " \
      "version only as three numbers, none with a leading zero, or as a pre-release of the form it makes, in the " \
      "file's spelling, so it can't tell whether #{stated} is higher than 0.4.0, and doesn't release v0.4.0 from " \
      "4f2a9c1: write a version it reads, such as 0.4.0, into the files that state one"
  end

  def unreadable(stated = "1.0.0-rc.1")
    text = version(stated)
    declare(text)
    tip({ GEM => text })
  end
end
