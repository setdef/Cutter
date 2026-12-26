# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectJudgedOnceTest < BisectTestCase
  # The first run finds the commit while the try that passed its failed job
  # still runs, and stops that try. Another push beats the revert.

  def initialize(name)
    super
    @clones = FakeClones.new(problem: Cutter::BuildCop::Later::Raced.new("another push reached trunk first"))
    failing(SECOND)
  end

  def test_finds_the_first_commit_again_without_trying_a_commit_again
    failing(FIRST)

    assert_found_twice(FIRST, PARENT)
  end

  def test_finds_a_later_commit_again_without_trying_a_commit_again
    assert_found_twice(SECOND, FIRST)
  end

  private

  def assert_found_twice(commit, before)
    found = [nil, "cancelled"].map do |conclusion|
      try(before, conclusion)
      [decision.action, decision.commit]
    end

    assert_equal [["revert", commit.sha]] * 2, found
  end

  def try(commit, conclusion)
    tried(commit, attempted(12, commit, Cutter::BuildCop::Attempt.new(1, conclusion)))
    hold_jobs(12 => [])
    hold(passed: { 12 => ["test"] })
    @github = @decision = nil
  end
end
