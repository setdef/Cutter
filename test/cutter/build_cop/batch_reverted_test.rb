# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopBatchRevertedTest < BuildCopTestCase
  # Trunk passed on PASSED, then took FIRST and BROKE, and the revert of
  # FIRST, whose run failed twice.
  FIRST = commit("reads TSV")
  UNDONE = commit("revert", "revert: feat: reads TSV\n\nThis reverts commit #{FIRST.sha}.\n")

  def initialize(name)
    super
    hold(trunk: [PASSED, FIRST, BROKE, UNDONE], runs: [again(2, UNDONE, "failure"), RUNS.last])
  end

  def test_reverts_the_one_commit_left_once_a_commit_and_its_revert_are_set_aside
    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_says_the_commit_is_the_only_one_that_isnt_a_revert_or_reverted
    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. It failed again, and #{BROKE.short} is the only commit " \
                 "it tested since the last passing run that isn't a revert or reverted, so the build cop reverts " \
                 "it, pushes the revert to trunk, and starts CI there.", decision.summary
  end

  def test_reports_a_run_whose_every_commit_is_a_revert_or_reverted
    hold(trunk: [PASSED, FIRST, UNDONE])

    assert_equal ["report", "**trunk**: CI run [2](#{PAGE}/2) failed. Each commit it tested since CI run " \
                            "[1](#{PAGE}/1), which passed, is a revert or reverted. trunk stays red until a person " \
                            "fixes it."], [decision.action, decision.summary]
  end
end
