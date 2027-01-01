# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandStableRerunTest < ReleaseCommandTestCase
  def test_moves_stable_when_the_job_runs_again_after_a_move_that_failed
    # The first run published v1.0.1, and failed to move stable.
    held(tags: { "v1.0.0" => RELEASED, "v1.0.1" => PREPARED }, releases: ["v1.0.0", "v1.0.1"], stable: RELEASED)
    release({}, note: { commit: PREPARED, tags: ["v1.0.1"] })

    assert_equal([["stable", PREPARED]], github.moved.map { [it.branch, it.commit] })
    assert_empty github.published
  end
end
