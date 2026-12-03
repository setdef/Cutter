# frozen_string_literal: true

require "test_helper"
require "support/branch_run"

class ReleaseTrunkExecutableTest < Minitest::Test
  def test_succeeds_for_a_push_to_trunk
    assert_equal 0, BranchRun.of(BranchRun::TRUNK).status
  end

  def test_writes_no_annotation_for_a_push_to_trunk
    assert_empty LogLines.annotations(BranchRun.of(BranchRun::TRUNK).out)
  end

  def test_only_reads_for_a_push_to_trunk
    assert_equal ["GET"], BranchRun.of(BranchRun::TRUNK).methods_used
  end

  def test_never_asks_for_the_runs_jobs_for_a_push_to_trunk
    refute_match(%r{actions/runs}, BranchRun.of(BranchRun::TRUNK).err)
  end
end
