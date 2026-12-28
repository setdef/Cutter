# frozen_string_literal: true

require "test_helper"
require "support/reverted_trunk"
require "support/untagged_test_case"

class ReleaseCommandUntaggedRevertedTest < UntaggedTestCase
  HOLD = "9d8e7f6 on trunk reverts bbbbbbb, which 4f2a9c1 contains, so Cutter doesn't release v0.4.0 from 4f2a9c1: " \
         "the run of 9d8e7f6, or of a later commit, releases the other changes when it passes"

  def test_releases_nothing_once_the_branch_reverted_a_commit_before_the_runs
    held(**RevertedTrunk::HELD)

    assert_equal 0, run_untagged
    assert_released_nothing_and_notes(HOLD)
  end

  def test_says_so_in_the_summary
    held(**RevertedTrunk::HELD)
    run_untagged

    assert_includes summary, "#{HOLD}\n"
  end

  def test_releases_nothing_once_the_branch_reverted_the_runs_commit
    held(**RevertedTrunk.naming(SHA))
    run_untagged

    assert_released_nothing_and_notes(HOLD.sub("bbbbbbb, which 4f2a9c1 contains", "4f2a9c1"))
  end

  def test_releases_past_the_revert_of_a_commit_that_came_after_the_runs
    trunk = [*HELD.fetch(:trunk), RevertedTrunk::BAD, RevertedTrunk::REVERT]
    held(**RevertedTrunk::HELD, trunk:)
    run_untagged

    assert_equal ["v0.4.0"], github.published.map(&:tag)
  end

  def test_releases_past_a_line_that_names_a_commit_the_branch_lacks
    held(**RevertedTrunk.naming("f" * 40))
    run_untagged

    assert_equal ["v0.4.0"], github.published.map(&:tag)
  end

  def test_asks_nothing_of_the_commits_after_the_runs_while_there_are_none
    run_untagged

    assert_empty github.requests & %i[contains? changed_files]
  end
end
