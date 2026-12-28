# frozen_string_literal: true

require "test_helper"
require "support/own_cut_test_case"

class OwnCutBranchTest < OwnCutTestCase
  # Runs that write the version in a commit on the branch.

  module Unsaid
    # What the settings file at the run's commit doesn't have.
    KEY = "tag-tested-commits-only: false\n"

    def file(path, commit) = super&.delete_prefix(KEY)
  end

  def test_writes_on_the_branch_in_a_project_that_does_not_say_which_commits_to_tag
    # A job of the run may have packed files from its tree, which states the
    # version before, for a job after the release to publish.
    hold_cut
    github.extend(Unsaid)
    run_untagged(NOTHING_DOWNLOADED)

    assert_wrote_on_the_branch
  end

  def test_writes_on_the_branch_in_a_run_with_an_artifact
    run_own({ "CUTTER_ARTIFACT" => "release" })

    assert_wrote_on_the_branch
  end

  def test_writes_on_the_branch_in_a_run_with_no_record_of_a_version_job
    run_own(record: nil)

    assert_wrote_on_the_branch
  end

  def test_writes_on_the_branch_in_a_project_that_pushes_its_tags
    run_own({ "CUTTER_RELEASE_WITHOUT_TAG" => "false" })

    assert_wrote_on_the_branch
  end

  def test_writes_on_the_branch_when_github_lists_the_tree_in_part
    cut(entries: { SHA => nil })
    run_own

    assert_wrote_on_the_branch
  end
end
