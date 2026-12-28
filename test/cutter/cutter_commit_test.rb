# frozen_string_literal: true

require "test_helper"
require "cutter/cutter_commit"

class CutterCommitTest < Minitest::Test
  def test_writes_the_subject_that_records_a_release
    assert_equal "chore: record v0.4.0 in the changelog", Cutter::CutterCommit.record("v0.4.0").to_s
  end

  def test_gives_the_tag_whose_release_it_records
    assert_equal([["v0.4.0"], ["invoice/v1.3.0"], ["v2.0.0-beta.10"]],
                 %w[v0.4.0 invoice/v1.3.0 v2.0.0-beta.10].map { Cutter::CutterCommit.record(it).dated_tags })
  end

  def test_gives_each_tag_of_a_release
    assert_equal %w[invoice/v0.4.0 receipt/v1.3.0],
                 Cutter::CutterCommit.release(%w[invoice/v0.4.0 receipt/v1.3.0]).dated_tags
  end

  def test_gives_no_dated_tag_for_a_subject_it_did_not_write
    ["fix: chore: record v0.4.0 in the changelog", "chore: release v0.4.0 again"].each do |subject|
      assert_empty Cutter::CutterCommit.new(subject).dated_tags
    end
  end

  def test_refuses_to_revert_the_commit_that_records_a_release
    assert_equal "it is the commit that records a release in the changelog",
                 Cutter::CutterCommit.record("v0.4.0").refusal
  end

  def test_refuses_to_revert_the_commit_of_a_release
    [["v0.4.0"], ["invoice/v0.4.0", "receipt/v1.3.0"], ["v2.0.0-beta.1"]].each do |tags|
      assert_equal "it is the commit that Cutter released", Cutter::CutterCommit.release(tags).refusal
    end
  end

  def test_has_no_refusal_for_a_subject_it_did_not_write
    assert_nil Cutter::CutterCommit.new("fix: undo CSV").refusal
  end
end
