# frozen_string_literal: true

require "test_helper"
require "cutter/issues/marker"
require "support/build_cop_issues_test_case"

class BuildCopCommandIssuesClosedTest < BuildCopIssuesTestCase
  def initialize(name)
    super
    @tracker = FakeTracker.new([open_issue(12, "build-cop trunk"), open_issue(13, "build-cop setup"),
                                open_issue(14, "build-cop release/1.0")])
  end

  def test_closes_the_issue_of_a_branch_it_reverted_and_of_the_setup_it_got_past
    command(ISSUES)

    assert_equal [12, 13], closed.sort
  end

  def test_closes_the_setup_issue_when_no_branch_has_a_run
    runs_on({})
    command(ISSUES)

    assert_equal [13], closed
  end

  def test_files_and_closes_nothing_for_a_step_that_a_later_run_takes
    @clones = FakeClones.new(problem: Cutter::BuildCop::Later.new("git push failed; the next run decides again"))

    assert_equal [0, [13], []], [command(ISSUES), closed, filed]
  end
end
