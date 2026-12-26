# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBlamedJobsTest < BisectTestCase
  # Two jobs failed on trunk, and `audit` fails at every commit.
  AUDIT = Cutter::BuildCop::RedJob.new("audit")

  def initialize(name)
    super
    hold(jobs: { 2 => [AUDIT, TEST] })
  end

  def test_lists_only_the_jobs_the_one_commit_broke_in_the_reverts_message
    hold(trunk: [PASSED, BROKE])
    tried_with(PASSED, [2, "failure"], [AUDIT])

    assert_equal "revert: feat: writes CSV\n\nThis reverts commit #{BROKE.sha}.\n\nFailed jobs, in #{PAGE}/2:\n\n" \
                 "- test\n", reverted_with
  end

  def test_lists_only_the_jobs_the_first_commit_of_a_batch_broke
    [SECOND, FIRST].each { tried_with(it, [2, "failure"], [AUDIT, TEST]) }
    tried_with(PARENT, [2, "failure"], [AUDIT])

    assert reverted_with.end_with?("\n\nFailed jobs, in #{PAGE}/2:\n\n- test\n")
  end

  def test_names_only_those_jobs_in_the_summary
    [SECOND, FIRST].each { tried_with(it, [2, "failure"], [AUDIT, TEST]) }
    tried_with(PARENT, [2, "failure"], [AUDIT])

    assert_includes decision.summary, "#{FIRST.short} is the first that fails test, so"
  end

  private

  def reverted_with
    decision
    clones.events.first.last
  end
end
