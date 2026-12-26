# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"
require "support/refused_try"

class BuildCopRetrialAppRefusedTest < RetrialTestCase
  include RefusedTry

  # The caller gives an App that isn't installed on the repository, and the
  # red commit and the one after it change a workflow file, so GitHub refuses
  # the run's token the try.
  LATER = commit("ci")

  def initialize(name)
    super
    never_tried
    hold(trunk: [PASSED, BROKE, LATER], files: [BROKE, LATER].to_h { [it.sha, [".github/workflows/ci.yml"]] },
         app: true)
    forbid(:create_branch)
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

  def test_gives_the_step_to_take_in_place_of_a_revert_that_github_refuses_too
    @clones = FakeClones.new(refusals: [FakeClones::WORKFLOWS])

    assert_kind_of Cutter::BuildCop::Revert::WithApp, decision.take(live).decision
  end

  def test_tells_a_person_after_a_first_failure_too_and_runs_the_failed_jobs_again
    failed_once

    assert_equal [true, [FakeCI::Rerun.new(2)]], [decision.take(live).left?, github.changes]
  end
end
