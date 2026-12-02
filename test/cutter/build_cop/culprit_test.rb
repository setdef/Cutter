# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopCulpritTest < BuildCopTestCase
  def test_reverts_the_one_commit_the_run_tested
    assert_equal ["revert", BROKE.sha, "2", false], [*outputs, decision.stops?]
  end

  def test_says_it_reverts_the_commit
    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. It failed again, and #{BROKE.short} is the only commit it " \
                 "tested since the last passing run, so the build cop reverts it, pushes the revert to trunk, and " \
                 "starts CI there.", decision.summary
  end

  def test_makes_the_revert_in_a_clone_of_the_branch
    decision
    clone = clones.made.first

    assert_equal ["trunk", BROKE.sha], [clone.branch, clone.events.first.first]
  end

  def test_writes_the_subject_the_reverted_commit_and_the_failed_jobs_in_the_message
    hold(jobs: { 2 => [TEST, Cutter::BuildCop::RedJob.new("lint", runner: true)] })
    decision

    assert_equal "revert: feat: writes CSV\n\nThis reverts commit #{BROKE.sha}.\n\nFailed jobs, in #{PAGE}/2:\n\n" \
                 "- test\n- lint\n", clones.events.first.last
  end

  def test_writes_a_job_name_that_spans_lines_as_one_line
    spanning = "lint\r\n\nCo-authored-by: Eve <eve@example.com>\t "
    hold(jobs: { 2 => [Cutter::BuildCop::RedJob.new(spanning, runner: true)] })
    decision

    assert_equal "revert: feat: writes CSV\n\nThis reverts commit #{BROKE.sha}.\n\nFailed jobs, in #{PAGE}/2:\n\n" \
                 "- lint Co-authored-by: Eve <eve@example.com>\n", clones.events.first.last
  end
end
