# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"
require "support/claimed_try_test_case"

class BuildCopCommandClaimedLaterTest < ClaimedTryTestCase
  def test_leaves_alone_a_try_of_a_run_that_waits_for_the_per_push_workflows_step
    # The build cop runs a red per-push run of release/1.0 again, and leaves the
    # CI workflow's red run there to a later run.
    hold(jobs: { 2 => [TEST], 12 => [TEST] },
         pushes: { "per-push.yml" => { "release/1.0" => [ci_run(12, BROKE, "failure")] } })
    hold(settings: "per-push-workflow: per-push.yml\n")
    release(again(2, BROKE, "failure"))

    assert_equal [FakeCI::Rerun.new(12)], changes
  end

  def test_leaves_it_alone_when_github_fails_to_say_which_tries_the_other_branch_waits_for
    release(again(2, BROKE, nil))
    failing_for_release

    assert_empty changes
  end

  private

  def failing_for_release
    asked = github.method(:commits)
    github.define_singleton_method(:commits) do |base, head|
      raise Cutter::GitHub::Error, "GitHub answered 502" if head == BROKE.sha

      asked.call(base, head)
    end
  end
end
