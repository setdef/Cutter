# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

class ReleaseMovedTagTest < ReleaseTestCase
  MOVED = { "v0.4.0" => "1a2b3c4#{'0' * 33}" }.freeze

  def test_stops_when_the_tag_points_at_another_commit_than_the_run_built
    github_with(jobs: PASSED, tag_commits: MOVED)

    assert_equal "v0.4.0 now points at 1a2b3c4, not 4f2a9c1, which this run built; " \
                 "push a new tag on the commit you mean to release", problem
  end

  def test_checks_that_the_tag_has_not_moved_before_it_checks_the_jobs
    github_with(jobs: [Cutter::Job.new(1, "test", "failure")], tag_commits: MOVED)

    assert_match(/now points at 1a2b3c4/, problem)
  end
end
