# frozen_string_literal: true

require "test_helper"
require "cutter/branch_commits"
require "cutter/build_cop/commit"

class BranchCommitsTest < Minitest::Test
  RUN = "https://github.com/acme/invoice/actions/runs/7"

  def self.commit(letter, message) = Cutter::BuildCop::Commit.new(sha: letter * 40, message:, parents: [])

  def self.revert(letter, of) = commit(letter, "revert: x\n\nThis reverts commit #{of.sha}.")

  def self.of(*newest_first) = Cutter::BranchCommits.new(newest_first)

  MADE = commit("a", "chore: release v0.4.0\n\n#{RUN} made this commit.\n")
  REVERT = revert("b", MADE)
  AGAIN = revert("c", REVERT)
  LATER = commit("d", "feat: y")

  def test_leaves_out_what_a_later_commit_takes_back
    assert_equal [LATER, REVERT], BranchCommitsTest.of(LATER, REVERT, MADE).standing.to_a
  end

  def test_counts_a_commit_again_once_its_revert_is_taken_back
    assert_equal [AGAIN, MADE], BranchCommitsTest.of(AGAIN, REVERT, MADE).standing.to_a
  end

  def test_finds_the_commit_that_a_run_made_and_none_of_another_run
    assert_equal([MADE, nil], [RUN, "/runs/8 "].map { BranchCommitsTest.of(LATER, MADE).made_by(it) })
  end

  def test_gives_the_tags_that_wait
    assert_equal([["v0.4.0"], []], [{}, { "v0.4.0" => MADE.sha }].map { BranchCommitsTest.of(LATER, MADE).waiting(it) })
  end

  def test_gives_the_tags_taken_back_only_while_the_revert_is_the_newest_commit
    assert_equal([["v0.4.0"], [], []],
                 [[REVERT, MADE], [LATER, REVERT, MADE], []].map { BranchCommitsTest.of(*it).taken_back })
  end
end
