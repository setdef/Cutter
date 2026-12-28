# frozen_string_literal: true

require "test_helper"
require "cutter/cutter_commit"

class CutterCommitTest < Minitest::Test
  def test_writes_the_subject_that_records_a_release
    assert_equal "chore: record v0.4.0 in the changelog", Cutter::CutterCommit.record("v0.4.0").to_s
  end

  def test_recognizes_the_subject_it_writes_for_a_projects_release
    assert_equal "0.4.0", Cutter::CutterCommit.new(Cutter::CutterCommit.record("v0.4.0").to_s).recorded_version
  end

  def test_recognizes_the_subject_it_writes_for_a_packages_release
    assert_equal "1.3.0", Cutter::CutterCommit.new(Cutter::CutterCommit.record("invoice/v1.3.0").to_s).recorded_version
  end

  def test_gives_the_tag_whose_release_it_records
    assert_equal "invoice/v1.3.0", Cutter::CutterCommit.record("invoice/v1.3.0").recorded_tag
  end

  def test_gives_no_recorded_tag_for_a_subject_it_did_not_write
    assert_nil Cutter::CutterCommit.version(["v0.4.0"]).recorded_tag
  end

  def test_gives_no_version_for_a_subject_it_did_not_write
    assert_nil Cutter::CutterCommit.new("fix: chore: record v0.4.0 in the changelog").recorded_version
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
