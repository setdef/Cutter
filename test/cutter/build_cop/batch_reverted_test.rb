# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "support/fails_after"

class BuildCopBatchRevertedTest < BuildCopTestCase
  include FailsAfter

  # Trunk passed on PASSED, then took FIRST and BROKE, and the revert of
  # FIRST, whose run failed twice.
  FIRST = commit("reads TSV")
  UNDONE = commit("revert", "revert: feat: reads TSV\n\nThis reverts commit #{FIRST.sha}.\n")

  def initialize(name)
    super
    fail_after(FIRST, BROKE, UNDONE)
  end

  def test_reverts_the_one_commit_left_once_a_commit_and_its_revert_are_set_aside
    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_says_the_commit_is_the_only_one_that_none_of_the_others_undoes
    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. It failed again, and #{BROKE.short} is the only commit " \
                 "it tested since the last passing run that none of the others undoes, so the build cop reverts " \
                 "it, pushes the revert to trunk, and starts CI there.", decision.summary
  end

  def test_still_reverts_the_commit_left_when_a_later_commit_reverts_one_set_aside
    hold(trunk: [PASSED, FIRST, BROKE, UNDONE, commit("again", "revert: x\n\nThis reverts commit #{FIRST.sha}.\n")])

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_keeps_a_commit_and_a_later_one_that_only_names_it_among_the_suspects
    @clones = FakeClones.new(mentions: [UNDONE.sha])

    assert_equal ["bisect", "", "2"], outputs
  end

  def test_reports_the_files_a_revert_of_the_one_commit_left_conflicts_in
    @clones = FakeClones.new(conflicts: ["lib/csv.rb"])

    assert_equal ["report", BROKE.sha], [decision.action, decision.commit]
  end

  def test_reports_a_run_whose_commits_undo_one_another
    fail_after(FIRST, UNDONE)

    assert_equal ["report", "**trunk**: CI run [2](#{PAGE}/2) failed. The commits it tested since CI run " \
                            "[1](#{PAGE}/1), which passed, undo one another. trunk stays red until a person " \
                            "fixes it."], [decision.action, decision.summary]
  end
end
