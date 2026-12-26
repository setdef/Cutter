# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectReportTest < BisectTestCase
  def test_reports_a_first_commit_whose_parent_fails_the_same_jobs
    found_first_with_failing_parent

    assert_equal [["report", FIRST.sha, "2"], true, []], [outputs, decision.stops?, clones.made]
  end

  def test_says_the_parent_fails_too
    found_first_with_failing_parent
    first, parent = [FIRST, PARENT].map(&:short)

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. Bisecting the 4 commits it tested since the last passing " \
                 "run found that #{first} is the first that fails test, in CI run [11](#{PAGE}/11), but its parent, " \
                 "#{parent}, fails test too in CI run [12](#{PAGE}/12), so the failure isn't #{first}'s: it began " \
                 "before it, or outside the repository, and the build cop reverts nothing. It runs the failed jobs " \
                 "at #{parent} again, less and less often, until the run is 24 hours old, or has had the 50 reruns " \
                 "GitHub allows.", decision.summary
  end

  def test_reports_a_batch_with_a_commit_that_changes_a_workflow_file
    hold(files: { THIRD.sha => [".github/workflows/ci.yml"] })

    assert_equal [["report", "", "2"], "**trunk**: CI run [2](#{PAGE}/2) failed. It tested 4 commits since the " \
                                       "last passing run, and #{THIRD.short} changes .github/workflows/ci.yml, so a " \
                                       "`bisect/` branch at a commit before it would hold a workflow file that " \
                                       "trunk doesn't, and GitHub refuses to make such a branch with the run's " \
                                       "token. The build cop doesn't bisect them. trunk stays red until a person " \
                                       "fixes it."], [outputs, decision.summary]
  end

  def test_reports_a_batch_when_a_later_commit_changes_a_workflow_file
    later = commit("ci")
    hold(trunk: [PASSED, FIRST, SECOND, THIRD, BROKE, later], files: { later.sha => [".github/workflows/ci.yml"] })

    assert_equal "report", decision.action
  end

  private

  def found_first_with_failing_parent
    failing(SECOND)
    failing(FIRST)
    failing_lately(PARENT)
  end
end
