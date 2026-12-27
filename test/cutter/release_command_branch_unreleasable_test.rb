# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"
require "support/unreleasable_repository"

class ReleaseCommandBranchUnreleasableTest < CommandTestCase
  BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze
  NOTHING = "commit=\nversion=\ntag=\npublished=false\nrecord=false\n"
  READS = %i[tags ancestor? release? file on_branch? branch_commit].freeze

  def test_says_a_minor_release_can_not_come_from_a_release_branch
    holding(UnreleasableRepository::FEATURE_ON_BRANCH)
    status = run_with(BRANCH.merge("GITHUB_REF_NAME" => "release/1.0"))

    assert_equal [0, "4f2a9c1 can't release as v1.1.0: it is on no branch Cutter releases from.\n", NOTHING, ""],
                 [status, summary, outputs, annotations]
  end

  def test_says_a_tag_that_exists_already_can_not_be_pushed_again
    holding(UnreleasableRepository::PATCH_RELEASED)
    status = run_with(BRANCH)

    assert_equal [0, "4f2a9c1 can't release as v1.0.1: the tag v1.0.1 exists already.\n", NOTHING, ""],
                 [status, summary, outputs, annotations]
  end

  def test_only_reads
    holding(UnreleasableRepository::FEATURE_ON_BRANCH)
    run_with(BRANCH.merge("GITHUB_REF_NAME" => "release/1.0"))

    assert_empty github.published
    assert_empty github.requests - READS
  end

  def test_asks_about_no_branch_for_a_tag_that_exists_already
    holding(UnreleasableRepository::PATCH_RELEASED)
    run_with(BRANCH)

    refute_includes github.requests, :on_branch?
  end

  private

  def holding(state) = @github = FakeGitHub.new(**state, jobs: PASSED)
end
