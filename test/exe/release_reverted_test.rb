# frozen_string_literal: true

require "test_helper"
require "support/reverted_execution"

class ReleaseRevertedExecutableTest < Minitest::Test
  HOLD = "on trunk reverts BAD, which 4f2a9c1 contains, so Cutter doesn't release v0.4.0 from 4f2a9c1"

  def test_succeeds
    assert_equal 0, RevertedExecution.run.status
  end

  def test_says_which_commit_is_reverted
    assert_includes RevertedExecution.run.out, HOLD
  end

  def test_makes_no_tag_and_no_release
    assert_empty(RevertedExecution.run.requests.reject { it.verb == "GET" })
  end
end
