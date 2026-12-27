# frozen_string_literal: true

require "test_helper"
require "support/own_cut_test_case"

class OwnCutBranchTest < OwnCutTestCase
  # Runs that write the version in a commit on the branch.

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
