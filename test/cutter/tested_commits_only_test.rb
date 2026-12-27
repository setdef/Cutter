# frozen_string_literal: true

require "test_helper"
require "support/own_cut_test_case"

class TestedCommitsOnlyTest < OwnCutTestCase
  TESTED = "tag-tested-commits-only: true\n#{SETTINGS}".freeze
  FILES = OwnCutTestCase::FILES.merge(".config/cutter.yml" => TESTED).freeze

  def test_writes_the_version_on_the_branch_of_a_project_with_no_artifact
    run_own

    assert_wrote_on_the_branch
  end

  def test_writes_the_version_on_the_branch_beside_a_build_that_had_nothing_to_build
    cut(jobs: [*PASSED, Cutter::Job.new(2, "package", "skipped")])
    hold_cut
    run_untagged({}, record: { cut: nil, tags: [] })

    assert_wrote_on_the_branch
  end

  def test_writes_nothing_while_another_job_failed
    cut(jobs: [*PASSED, Cutter::Job.new(2, "lint", "failure"), Cutter::Job.new(3, "package", "skipped")])
    hold_cut
    run_untagged({}, record: { cut: nil, tags: [] })

    assert_released_nothing_and_warns("lint did not pass in this run, so v0.4.0 is not released")
  end

  def test_tags_no_commit_that_a_record_says_was_cut
    run_cut

    assert_empty github.created
  end

  def test_releases_a_tested_commit_whose_files_state_the_version
    declare(version("0.4.0"), settings: TESTED)
    run_untagged({}, record: { cut: SHA })

    assert_equal([["v0.4.0", SHA]], github.created.map { [it.tag, it.commit] })
  end
end
