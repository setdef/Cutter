# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialJudgedOnceTest < RetrialTestCase
  # The try of the commit before has passed the failed job, and its other jobs
  # still run, when the build cop judges the commit.
  MERGE = commit("merges a branch", parents: 2)

  EARLY = HeldCI::Ended.new([], [JobTimes.passed("test", BuildCopClock::CREATED - 900)])

  def test_reports_a_commit_it_never_reverts_again_in_its_next_run
    hold(trunk: [PASSED, MERGE], runs: [again(2, MERGE, "failure"), RUNS.last])

    assert_equal %w[report report], [judged, judged_next]
  end

  def test_reverts_in_the_next_run_when_another_push_beat_the_revert
    @clones = FakeClones.new(problem: Cutter::BuildCop::Later::Raced.new("another push reached trunk first"))

    assert_equal %w[revert revert], [judged, judged_next]
  end

  def test_remembers_a_pass_in_a_rerun_it_stopped
    # The first attempt passed too early, and the job passed again beside the
    # commit's, in a rerun whose other jobs the build cop then stopped.
    before([2, "cancelled"], passed: ["test"])
    hold(attempts: { [TRY, 1] => Cutter::BuildCop::Attempt.new(1, "success") })
    answer_attempts { |*attempt| EARLY if attempt == [TRY, 1] }

    assert_equal "revert", decision.action
  end

  private

  def judged
    before([1, nil], passed: ["test"])
    hold(branches: [BRANCH])
    taken
    decision.action
  end

  def judged_next
    # GitHub as the first run left it.
    before([1, "cancelled"], passed: ["test"])
    hold(branches: [])
    @github = @decision = nil
    decision.action
  end
end
