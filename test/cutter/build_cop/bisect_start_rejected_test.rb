# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"
require "cutter/build_cop/refused"
require "cutter/github/error"

class BuildCopBisectStartRejectedTest < BisectTestCase
  BRANCH = BRANCHES.fetch(SECOND)
  SAME = "a later run gets the same answer until you put your setup right"

  def test_stays_for_a_person_when_github_rejects_the_start_of_ci_on_the_branch
    reject("GitHub answered 404 to POST x")

    assert_equal "GitHub answered 404 to POST x; ci.yml did not start on #{BRANCH}; #{SAME}", decision.take(live).to_s
  end

  def test_fails_the_run_through_the_problem_it_gives
    reject("GitHub answered 404 to POST x")

    assert_kind_of Cutter::BuildCop::Refused, decision.take(live)
  end

  private

  def reject(message)
    error = Cutter::GitHub::Rejected.new(message, status: 404)
    github.define_singleton_method(:start_workflow) { |*| raise error }
  end
end
