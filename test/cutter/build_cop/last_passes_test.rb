# frozen_string_literal: true

require "test_helper"
require "support/skipped_test_case"

class BuildCopLastPassesTest < SkippedTestCase
  LOOKED = Cutter::BuildCop::LastPasses::LOOKED

  def test_finds_a_pass_in_the_last_run_it_looks_at
    skip_in(LOOKED - 1)

    assert_equal "bisect", decision.action
  end

  def test_looks_no_further
    skip_in(LOOKED)

    # It asks for the jobs of both attempts of the red run too.
    assert_equal ["report", LOOKED + 2], [decision.action, github.requests.count(:attempt_jobs)]
  end

  def test_passes_over_a_run_that_neither_passed_nor_failed
    canceled = ci_run(4, SECOND, "cancelled")
    hold(runs: held.fetch(:runs).dup.insert(2, canceled))
    hold_passed(4 => ["test"])

    assert_includes decision.summary, "It tested 4 commits since test last passed"
  end

  private

  def skip_in(count)
    # That many runs passed without the job after the one in which it passed.
    ids = (100...(100 + count)).to_a
    hold(runs: [RUNS.first, *ids.map { ci_run(it, THIRD, "success") }, RUNS.last])
    hold_passed(ids.to_h { [it, ["lint"]] })
  end
end
