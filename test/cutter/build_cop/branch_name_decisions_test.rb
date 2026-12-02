# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "support/shown_branch"

class BuildCopBranchNameDecisionsTest < BuildCopTestCase
  include ShownBranch

  FIRST = commit("reads TSV")

  def test_shows_the_branch_of_a_rerun_as_the_text_it_is
    hold(runs: [ci_run(2, BROKE, "failure"), ci_run(1, PASSED, "success")])

    assert_includes decision.summary, "**#{SHOWN}**: CI run [2](#{PAGE}/2) failed. A failed job"
  end

  def test_shows_the_branch_of_a_revert_as_the_text_it_is
    assert_includes decision.summary, "so the build cop reverts it, pushes the revert to #{SHOWN}, and starts CI there."
  end

  def test_shows_the_branch_of_a_report_as_the_text_it_is
    hold(runs: [again(2, PASSED, "failure"), ci_run(1, PASSED, "success")])

    assert_includes decision.summary, "which passed. #{SHOWN} stays red until a person fixes it."
  end

  def test_shows_the_branch_of_a_run_with_no_passing_run_before_it_as_the_text_it_is
    hold(runs: [RUNS.first])

    assert_includes decision.summary, "No earlier CI run on #{SHOWN} passed among the runs"
  end

  def test_shows_the_branch_of_a_batch_as_the_text_it_is
    hold(trunk: [PASSED, FIRST, BROKE])

    assert_includes decision.summary, "and one of them broke #{SHOWN}. To find it, the build cop pushes"
  end

  def test_shows_the_branch_of_a_revert_that_conflicts_as_the_text_it_is
    @clones = FakeClones.new(conflicts: %w[lib/invoice.rb])

    assert_includes decision.summary, "its revert doesn't apply cleanly to #{SHOWN} as it stands"
  end
end
