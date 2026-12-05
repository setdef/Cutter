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

    assert_released_nothing_and_warns("the version files at 4f2a9c1 don't all state 0.4.0: lib/invoice/version.rb " \
                                      "states 1.0.0-rc.1, and Cutter can't tell whether a version that isn't three " \
                                      "numbers is higher than 0.4.0, so it releases nothing from 4f2a9c1: write a " \
                                      "version of three numbers, such as 0.4.0, into the files that state one")
  end

  private

  def unreadable
    text = version("1.0.0-rc.1")
    declare(text)
    tip({ GEM => text })
  end
end
