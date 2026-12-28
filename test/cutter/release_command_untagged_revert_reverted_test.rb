# frozen_string_literal: true

require "test_helper"
require "support/reverted_trunk"
require "support/untagged_test_case"

class ReleaseCommandUntaggedRevertRevertedTest < UntaggedTestCase
  def test_releases_once_a_revert_of_the_revert_lifted_it
    held(**RevertedTrunk.restored)
    run_untagged

    assert_equal ["v0.4.0"], github.published.map(&:tag)
  end

  def test_releases_nothing_once_that_was_reverted_too
    held(**RevertedTrunk.reverted_again)
    run_untagged

    assert_empty github.created
    assert_includes annotations, "9d8e7f6 on trunk reverts bbbbbbb, which 4f2a9c1 contains"
  end
end
