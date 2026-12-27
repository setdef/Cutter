# frozen_string_literal: true

require "test_helper"
require "support/cut_test_case"

class CutReleaseTest < CutTestCase
  def test_tags_the_cut_commit
    run_cut

    assert_equal [FakeTags::Created.new("v0.4.0", CUT, :run)], github.created
  end

  def test_publishes_the_release_with_the_runs_files_and_pushes_nothing
    status = run_cut

    assert_equal [0, ["v0.4.0"], []], [status, github.published.map(&:tag), checkout.pushed]
  end

  def test_hands_the_cut_commit_to_later_jobs_and_to_the_record_step
    run_cut

    assert_includes outputs, "commit=#{CUT}\nversion=0.4.0\ntag=v0.4.0\npublished=true\nrecord=true\n"
  end

  def test_publishes_from_the_tag_that_an_earlier_try_made_on_the_cut_commit
    cut(beside: { CUT => SHA }, tags: { **HELD.fetch(:tags), "v0.4.0" => CUT })
    run_cut

    assert_equal [[], ["v0.4.0"]], [github.created, github.published.map(&:tag)]
  end

  def test_leaves_the_tag_on_another_cut_commit_to_the_run_that_built_it
    cut(beside: { "9c8b7a6" => SHA }, tags: { **HELD.fetch(:tags), "v0.4.0" => "9c8b7a6" })
    run_cut

    assert_includes annotations, "::notice::v0.4.0 points at 9c8b7a6, which this run didn't build"
  end
end
