# frozen_string_literal: true

require "test_helper"
require "cutter/cutter_commit"

class CutterCommitVersionTest < Minitest::Test
  VERSION_REFUSAL = "it is the commit that writes a version into the version files, and a person puts the cause " \
                    "right, in the version-files declarations or in what the version broke"

  def test_writes_the_subject_that_writes_a_projects_version
    assert_equal "chore: write v0.4.0 into the version files", Cutter::CutterCommit.version(["v0.4.0"]).to_s
  end

  def test_writes_the_subject_that_writes_the_versions_of_several_packages
    assert_equal "chore: write invoice/v0.4.0, receipt/v1.3.0 into the version files",
                 Cutter::CutterCommit.version(["invoice/v0.4.0", "receipt/v1.3.0"]).to_s
  end

  def test_refuses_to_revert_the_commit_that_writes_a_version
    assert_equal VERSION_REFUSAL, Cutter::CutterCommit.version(["v0.4.0"]).refusal
  end

  def test_refuses_to_revert_the_commit_that_writes_versions_without_the_v
    assert_equal VERSION_REFUSAL, Cutter::CutterCommit.version(["invoice/0.4.0", "receipt/1.3.0"]).refusal
  end

  def test_refuses_to_revert_the_commit_that_writes_the_versions_of_several_packages
    assert_equal VERSION_REFUSAL, Cutter::CutterCommit.version(["invoice/v0.4.0", "receipt/v1.3.0"]).refusal
  end

  def test_has_no_refusal_for_a_subject_that_only_ends_in_a_version_commits
    assert_nil Cutter::CutterCommit.new("fix: chore: write v0.4.0 into the version files").refusal
  end

  def test_has_no_refusal_for_a_subject_that_goes_on_after_a_version_commits
    assert_nil Cutter::CutterCommit.new("chore: write v0.4.0 into the version files again").refusal
  end

  def test_has_no_refusal_for_a_subject_that_writes_something_that_is_no_tag
    assert_nil Cutter::CutterCommit.new("chore: write the docs into the version files").refusal
  end

  def test_gives_the_tags_a_commit_writes
    assert_equal ["invoice/v0.4.0", "receipt/v1.3.0"],
                 Cutter::CutterCommit.version(["invoice/v0.4.0", "receipt/v1.3.0"]).written_tags
  end

  def test_gives_no_written_tags_for_a_subject_it_did_not_write
    assert_nil Cutter::CutterCommit.record("v0.4.0").written_tags
  end

  def test_gives_no_recorded_version_for_the_commit_that_writes_a_version
    assert_nil Cutter::CutterCommit.version(["v0.4.0"]).recorded_version
  end
end
