# frozen_string_literal: true

require "test_helper"
require "support/release_command_tag_test_case"

class ReleaseCommandStableAgainTest < ReleaseCommandTagTestCase
  def test_moves_stable_in_the_next_run_after_a_move_that_failed
    # The run that released 1.0.0 couldn't move stable, and this one has
    # nothing to release.
    first(releases: ["v0.3.2", "v1.0.0"])

    assert_equal 0, release({}, note: nil)
    assert_equal ["stable"], github.moved.map(&:branch)
  end

  def test_moves_stable_that_lags_to_the_highest_release
    nothing_to_release(releases: ["v0.3.2", "v1.0.0"], stable: RELEASED)

    assert_equal([["stable", PREPARED, RELEASED]], github.moved.map { [it.branch, it.commit, it.from] })
  end

  def test_passes_over_a_higher_tag_that_has_no_release
    nothing_to_release(releases: ["v0.3.2", "v1.0.0"], tags: { "v1.0.0" => PREPARED, "v1.1.0" => LATER })

    assert_equal [PREPARED], github.moved.map(&:commit)
  end

  private

  def nothing_to_release(**state)
    first(**state)
    release({}, note: nil)
  end
end
