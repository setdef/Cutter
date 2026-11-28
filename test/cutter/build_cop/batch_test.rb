# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopBatchTest < BuildCopTestCase
  FIRST = commit("reads TSV")

  def test_would_bisect_several_commits
    hold(trunk: [PASSED, FIRST, BROKE])

    assert_equal ["bisect", "", "2", true], [*outputs, decision.stops?]
  end

  def test_says_it_would_bisect_and_leaves_the_branch_red
    hold(trunk: [PASSED, FIRST, BROKE])

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. It tested 2 commits since the last passing run, from " \
                 "#{FIRST.short} to #{BROKE.short}, and one of them broke trunk. The build cop would bisect them to " \
                 "find it, and this version of it doesn't bisect, so trunk stays red until a person fixes it.",
                 decision.summary
  end

  def test_reports_a_run_that_tested_no_commit_since_a_pass
    hold(runs: [again(2, PASSED, "failure"), ci_run(1, PASSED, "success")])

    assert_equal [["report", "", "2"], "**trunk**: CI run [2](#{PAGE}/2) failed. It tested no commit since CI run " \
                                       "[1](#{PAGE}/1), which passed. trunk stays red until a person fixes it."],
                 [outputs, decision.summary]
  end

  def test_reports_a_run_with_no_passing_run_before_it
    hold(runs: [RUNS.first])

    assert_equal ["report", "**trunk**: CI run [2](#{PAGE}/2) failed. No earlier CI run on trunk passed among the " \
                            "runs the build cop read, so it can't tell which commits this run tested. trunk stays " \
                            "red until a person fixes it."], [decision.action, decision.summary]
  end
end
