# frozen_string_literal: true

require "test_helper"
require "support/own_cut_test_case"
require "support/reverted_trunk"

class OwnCutHoldTest < OwnCutTestCase
  def test_makes_no_commit_when_another_job_failed
    cut(jobs: [Cutter::Job.new(1, "test", "failure"), Cutter::Job.new(9, "release / release", nil)])
    run_own

    assert_released_nothing_and_warns("test did not pass in this run, so v0.4.0 is not released")
    assert_cut_nothing
  end

  def test_makes_no_commit_once_a_later_one_reverts_the_change
    cut(**RevertedTrunk::HELD.except(:files, :tags))
    run_own

    assert_includes annotations, "9d8e7f6 on trunk reverts bbbbbbb, which 4f2a9c1 contains, so Cutter doesn't release"
    assert_cut_nothing
  end

  def test_makes_no_commit_when_the_two_workflows_ran_other_commits_of_cutter
    run_own(record: { cutter: "1a2b3c4#{'0' * 33}" })

    assert_released_nothing_and_warns("the version workflow ran Cutter at 1a2b3c4, and the release workflow at " \
                                      "c0ffee0, so Cutter releases nothing: pin both at one commit")
    assert_cut_nothing
  end

  def test_leaves_a_version_that_a_person_raised_past_the_preview
    declare(version("1.0.0"), settings: UNTESTED)
    run_untagged(NOTHING_DOWNLOADED)

    assert_includes annotations, "::notice::#{GEM} states 1.0.0, higher than 0.4.0"
    assert_cut_nothing
  end

  def test_leaves_the_release_to_a_later_run_when_github_fails_the_commit
    hold_cut
    github.define_singleton_method(:create_commit) { |*| raise Cutter::GitHub::Error, "GitHub answered 502" }

    assert_equal 0, run_untagged(NOTHING_DOWNLOADED)
    assert_released_nothing_and_warns("GitHub answered 502; a later run for trunk releases what this one left")
  end
end
