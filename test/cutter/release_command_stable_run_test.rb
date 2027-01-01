# frozen_string_literal: true

require "test_helper"
require "support/release_command_tag_test_case"

class ReleaseCommandStableRunTest < ReleaseCommandTagTestCase
  FAILED = [Cutter::Job.new(1, "test", "failure"), PASSED.last].freeze

  def test_moves_stable_in_a_run_whose_release_is_held
    held(jobs: FAILED, tags: { "v1.0.0" => RELEASED }, releases: ["v1.0.0"])
    release({}, note: { commit: PREPARED, tags: ["v1.1.0"] })

    assert_equal [RELEASED], github.moved.map(&:commit)
  end

  def test_moves_stable_once_for_a_release_of_the_run
    held(stable: RELEASED, tags: { "v1.0.0" => PREPARED }, releases: ["v1.0.0"])
    release({}, note: { commit: PREPARED, tags: ["v1.0.0"] })

    assert_equal 1, github.moved.size
  end

  def test_leaves_stable_to_the_runs_of_trunk
    first(releases: ["v1.0.0"], branches: { "release/1.0" => [RELEASED, PREPARED] })
    release({ "GITHUB_REF_NAME" => "release/1.0" }, note: nil)

    assert_empty github.moved
  end
end
