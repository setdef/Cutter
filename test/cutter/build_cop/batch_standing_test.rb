# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "support/fails_after"

class BuildCopBatchStandingTest < BuildCopTestCase
  include FailsAfter

  # Trunk passed on PASSED, then took FIRST, and a revert of FIRST.
  FIRST = commit("reads TSV")
  UNDONE = commit("revert", "revert: feat: reads TSV\n\nThis reverts commit #{FIRST.sha}.\n")

  def test_leaves_the_commit_a_revert_of_a_revert_puts_back_to_a_person
    redone = commit("redo", "revert: revert: feat: reads TSV\n\nThis reverts commit #{UNDONE.sha}.\n")
    fail_after(FIRST, UNDONE, redone)

    assert_equal [["report", redone.sha, "2"], "**trunk**: CI run [2](#{PAGE}/2) failed. #{redone.short} is the " \
                                               "only commit it tested since the last passing run that none of the " \
                                               "others undoes, #{BESIDE}, and the build cop doesn't revert it: it is " \
                                               "a revert. trunk stays red until a person fixes it."],
                 [outputs, decision.summary]
  end

  def test_leaves_a_second_revert_of_a_commit_to_a_person
    again = commit("again", "revert: feat: reads TSV\n\nThis reverts commit #{FIRST.sha}.\n")
    fail_after(FIRST, UNDONE, again)

    assert_equal ["report", again.sha, "2"], outputs
  end

  def test_keeps_a_revert_of_a_commit_before_the_batch_among_the_suspects
    outside = commit("outside", "revert: feat: reads CSV\n\nThis reverts commit #{PASSED.sha}.\n")
    fail_after(outside, BROKE)

    assert_equal ["bisect", "", "2"], outputs
  end

  def test_asks_git_nothing_about_a_commit_of_no_commit_the_run_tested
    outside = commit("outside", "revert: feat: reads CSV\n\nThis reverts commit #{PASSED.sha}.\n")
    fail_after(FIRST, outside, BROKE)
    decision

    assert_empty clones.asked
  end

  def test_asks_git_only_about_the_commit_a_line_names_among_many
    first = FIRST.sha
    many = commit("many", "revert: x\n\nThis reverts commit #{PASSED.sha}.\nThis reverts commit #{first}.\n")
    fail_after(FIRST, many, BROKE)
    decision

    assert_equal [[many.sha, first]], clones.asked
  end
end
