# frozen_string_literal: true

require "test_helper"
require "support/skipped_test_case"

class BuildCopTidiedSkippedTest < SkippedTestCase
  def initialize(name)
    super
    # A later run passed while the build cop bisected the commits since the job
    # last passed, which began before the last run that passed.
    hold(runs: [ci_run(3, BROKE, "success"), *held.fetch(:runs)])
    tried_with(SECOND, [1, nil], [])
  end

  def test_ends_a_try_of_a_commit_from_before_the_last_passing_run
    deletions = branched(SECOND)

    assert_equal [FakeCI::Canceled.new(10), *deletions], taken
  end
end
