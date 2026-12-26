# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"
require "support/refused_try"

class BuildCopRetrialAppRefusedTest < RetrialTestCase
  include RefusedTry

  # The caller gives an App that isn't installed on the repository, and a
  # commit after the red one changes a workflow file, so the try needs it.
  LATER = commit("ci")

  def initialize(name)
    super
    never_tried
    hold(trunk: [PASSED, BROKE, LATER], files: { LATER.sha => [".github/workflows/ci.yml"] }, app: true)
    refuse(:create_branch_with_app)
  end

  def test_tells_a_person_that_github_refuses_the_app
    problem = decision.take(live)

    assert_equal ["GitHub answered 422; #{Cutter::BuildCop::Refused::SAME}", true], [problem.to_s, problem.left?]
  end

  def test_still_reverts_the_commit
    taken

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_tells_a_person_after_a_first_failure_too_and_runs_the_failed_jobs_again
    failed_once

    assert_equal [true, [FakeCI::Rerun.new(2)]], [decision.take(live).left?, github.changes]
  end
end
