# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

class ReleaseTrunkTest < ReleaseTestCase
  def test_stops_a_tag_on_a_commit_off_trunk
    github_with(jobs: PASSED, trunk: ["b" * 40])

    assert_equal "v0.4.0 points at 4f2a9c1, which is on no branch Cutter releases from", problem
  end

  def test_checks_trunk_before_it_asks_for_the_jobs
    github_with(jobs: [Cutter::Job.new(1, "test", "failure")], trunk: ["b" * 40])

    assert_equal "v0.4.0 points at 4f2a9c1, which is on no branch Cutter releases from", problem
  end
end
