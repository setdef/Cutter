# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandBranchTest < CommandTestCase
  BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze
  READS = %i[tags ancestor? in_history? release? file on_branch? tree].freeze

  def test_succeeds_for_trunk
    assert_equal 0, run_with(BRANCH)
  end

  def test_succeeds_for_a_manual_run_on_trunk
    assert_equal 0, run_with(BRANCH.merge("GITHUB_EVENT_NAME" => "workflow_dispatch"))
  end

  def test_says_for_a_release_branch_which_release_the_commit_would_make
    status = run_with(BRANCH.merge("GITHUB_REF_NAME" => "release/1.0"))

    assert_equal [0, "commit=#{SHA}\nversion=0.4.0\ntag=v0.4.0\npublished=false\nrecord=false\n"], [status, outputs]
  end

  def test_sets_the_outputs_of_the_release_the_commit_would_make
    run_with(BRANCH)

    assert_equal "commit=#{SHA}\nversion=0.4.0\ntag=v0.4.0\npublished=false\nrecord=false\n", outputs
  end

  def test_says_in_the_summary_which_release_the_commit_would_make
    run_with(BRANCH)

    assert_equal "4f2a9c1 would release as v0.4.0: " \
                 "CHANGELOG.md lists 2 new entries under Unreleased, one of them under Added and one under Changed.\n",
                 summary
  end

  def test_writes_no_annotation
    run_with(BRANCH)

    assert_empty annotations
  end

  def test_publishes_nothing_and_only_reads
    run_with(BRANCH)

    assert_empty github.published
    assert_empty github.requests - READS
  end
end
