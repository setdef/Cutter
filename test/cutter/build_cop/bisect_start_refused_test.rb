# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"
require "cutter/build_cop/later"
require "cutter/github/error"

class BuildCopBisectStartRefusedTest < BisectTestCase
  BRANCH = BRANCHES.fetch(SECOND)

  def test_says_the_next_run_starts_ci_again_when_github_refuses_to_start_it
    refuse("GitHub answered 422 to POST x")

    assert_equal "GitHub answered 422 to POST x; ci.yml did not start on #{BRANCH}; the build cop's next run " \
                 "starts it there again", decision.take(live).to_s
  end

  def test_leaves_the_branch_it_made
    refuse("GitHub answered 422 to POST x")
    decision.take(live)

    assert_equal [FakeCI::Created.new(BRANCH, SECOND.sha)], github.changes
  end

  private

  def refuse(message) = github.define_singleton_method(:start_workflow) { |*| raise Cutter::GitHub::Error, message }
end
