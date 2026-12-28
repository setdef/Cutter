# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopBranchTest < BuildCopTestCase
  LATER = commit("reads TSV")

  def test_does_nothing_when_the_newest_run_passed
    hold(runs: [ci_run(3, LATER, "success"), *RUNS])

    assert_equal ["none", "", ""], outputs
  end

  def test_says_the_branch_is_green_when_the_newest_run_passed
    hold(runs: [ci_run(3, LATER, "success"), *RUNS])

    assert_equal "**trunk**: trunk is green: CI run [3](#{PAGE}/3) passed on #{LATER.short}, so there is nothing to " \
                 "do.", decision.summary
  end

  def test_does_nothing_without_a_run_that_passed_or_failed
    hold(runs: [ci_run(3, LATER, "cancelled")])

    assert_equal ["none", "**trunk**: no CI run on trunk passed or failed among the runs the build cop read."],
                 [decision.action, decision.summary]
  end

  def test_asks_for_cutters_commits_alone_when_the_two_newest_runs_passed
    hold(runs: [ci_run(4, LATER, "success"), ci_run(3, LATER, "success"), *RUNS])
    @tried = {}
    decision

    assert_equal [:own_commits], github.requests
  end

  def test_asks_for_the_commits_since_a_red_run_when_the_one_after_it_passed
    # Cutter's version number may be what broke the red one.
    hold(runs: [ci_run(3, LATER, "success"), *RUNS])
    @tried = {}
    decision

    assert_equal %i[own_commits commits], github.requests
  end
end
