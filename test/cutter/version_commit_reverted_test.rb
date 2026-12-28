# frozen_string_literal: true

require "test_helper"
require "support/reverted_trunk"
require "support/version_commit_test_case"

class VersionCommitRevertedTest < VersionCommitTestCase
  def test_writes_no_version_for_a_change_the_branch_has_reverted
    behind(**RevertedTrunk::HELD)
    run_untagged

    assert_empty written
    assert_released_nothing_and_notes("9d8e7f6 on trunk reverts bbbbbbb, which 4f2a9c1 contains, so Cutter doesn't " \
                                      "release v0.4.0 from 4f2a9c1: the run of 9d8e7f6, or of a later commit, " \
                                      "releases the other changes when it passes")
  end

  def test_writes_the_version_past_a_commit_that_reverts_nothing
    behind(**RevertedTrunk::HELD, messages: {})
    run_untagged

    assert_equal ["chore: write v0.4.0 into the version files"], written.map(&:first)
  end

  def test_writes_nothing_for_a_branch_that_is_gone_but_what_git_makes_of_it
    github.define_singleton_method(:tip_of) { |_branch| nil }
    run_untagged

    assert_equal 1, checkout.fetches
  end
end
