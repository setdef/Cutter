# frozen_string_literal: true

require "test_helper"
require "cutter/cutter_commit"

class CutterCommitVersionTest < Minitest::Test
  # A project that upgrades has such commits, which Cutter 2 made.
  VERSION_REFUSAL = "it is the commit that writes a version into the version files, and a person puts the cause " \
                    "right, in the version-files declarations or in what the version broke"

  def self.refusal(subject) = Cutter::CutterCommit.new(subject).refusal

  def test_refuses_to_revert_the_commit_that_wrote_a_version
    ["v0.4.0", "invoice/v0.4.0, receipt/v1.3.0", "v2.0.0-beta.1"].each do |tags|
      assert_equal VERSION_REFUSAL, CutterCommitVersionTest.refusal("chore: write #{tags} into the version files")
    end
  end

  def test_has_no_refusal_for_a_subject_that_only_ends_in_a_version_commits
    assert_nil CutterCommitVersionTest.refusal("fix: chore: write v0.4.0 into the version files")
  end

  def test_has_no_refusal_for_a_subject_that_goes_on_after_a_version_commits
    assert_nil CutterCommitVersionTest.refusal("chore: write v0.4.0 into the version files again")
  end

  def test_has_no_refusal_for_a_subject_that_writes_something_that_is_no_tag
    assert_nil CutterCommitVersionTest.refusal("chore: write the docs into the version files")
  end
end
