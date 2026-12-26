# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "cutter/build_cop/live"
require "cutter/build_cop/workflows"

class BuildCopLiveTest < BuildCopTestCase
  def test_runs_the_failed_jobs_again
    hold(runs: [ci_run(2, BROKE, "failure"), RUNS.last])
    @tried = TRYING

    assert_equal [nil, [FakeCI::Rerun.new(2)]], [decision.take(live), github.changes]
  end

  def test_pushes_the_revert_and_starts_ci_on_the_branch
    result = decision.take(live)

    assert_equal [nil, :push, [FakeCI::Started.new("ci.yml", "trunk")]],
                 [result, clones.events.last, github.changes]
  end

  def test_starts_no_ci_when_the_push_didnt_land
    @clones = FakeClones.new(problem: Cutter::BuildCop::Later.new("trunk moved"))

    assert_equal ["trunk moved", []], [decision.take(live).to_s, github.changes]
  end

  def test_says_it_took_each_step
    assert_equal "The build cop took each step below.", live.summary
  end

  private

  def live = Cutter::BuildCop::Live.new(github, Cutter::BuildCop::Workflows.new("ci.yml", nil), :app)
end
