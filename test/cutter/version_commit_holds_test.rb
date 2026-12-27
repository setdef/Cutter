# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/version_commit_test_case"

class VersionCommitHoldsTest < VersionCommitTestCase
  include IssueChanges

  ISSUES = { "CUTTER_ISSUES" => "true" }.freeze
  REFUSED = "!\tHEAD:refs/heads/trunk\t[remote rejected] (protected branch hook declined)\n"
  RELEASE_ISSUE = "Cutter can't finish the release of `v0.4.0`"

  def test_warns_and_files_an_issue_for_a_file_with_no_line_its_declaration_describes
    declare("module Invoice\nend\n")

    assert_equal [0, [RELEASE_ISSUE], 0], [run_untagged(ISSUES), filed_titles, checkout.fetches]
  end

  def test_says_how_to_put_a_declaration_right
    declare("module Invoice\nend\n")
    run_untagged

    assert_released_nothing_and_warns("the version files at 4f2a9c1 don't all state 0.4.0: lib/invoice/version.rb " \
                                      "has no line its declaration describes, so Cutter can't write 0.4.0 into " \
                                      "them, and doesn't release v0.4.0 from 4f2a9c1: put the version-files " \
                                      "setting right")
  end

  def test_notes_every_lost_race
    tip({ GEM => version("0.3.2") }, answers: [FakeCheckout::LOST] * 3)
    run_untagged

    assert_includes annotations, "::notice::the version files at 4f2a9c1 don't all state 0.4.0: " \
                                 "lib/invoice/version.rb states 0.3.2, and trunk moved under every try to write " \
                                 "them, so Cutter doesn't release v0.4.0 from 4f2a9c1: a later run writes them\n"
  end

  def test_warns_when_the_workflow_does_not_start
    github.define_singleton_method(:start_workflow) { |*| raise Cutter::GitHub::Rejected, "GitHub answered 422" }
    run_untagged

    assert_includes annotations, "and ci.yml did not start there: GitHub answered 422; the next run on trunk tests " \
                                 "c0ffee1\n"
  end
end
