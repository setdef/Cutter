# frozen_string_literal: true

require "support/live_hands"
require "support/build_cop_test_case"

class RetrialTestCase < BuildCopTestCase
  # Trunk passed on PASSED and failed on BROKE, the one commit after it, and
  # the build cop tries PASSED again on its `bisect/` branch.
  include LiveHands

  BRANCH = "bisect/#{PASSED.sha}".freeze
  STARTED = [FakeCI::Created.new(BRANCH, PASSED.sha), FakeCI::Started.new("ci.yml", BRANCH)].freeze
  TRY = 9

  private

  def assert_spares_the_commit
    # The build cop reports the commit, and changes nothing on GitHub.
    assert_equal [["report", BROKE.sha, "2"], []], [outputs, taken]
  end

  def failed_once = hold(runs: [ci_run(2, BROKE, "failure"), RUNS.last])

  def never_tried = @tried = {}

  def answer_attempts
    # The block gives how the jobs of one attempt of a run ended, or nil for
    # what the test holds.
    asked = github.method(:attempt_jobs)
    github.define_singleton_method(:attempt_jobs) do |run, attempt|
      yield(run, attempt) || asked.call(run, attempt)
    end
  end

  def before(attempt, red: [], passed: nil)
    # The newest run on the branch: how its latest attempt ended, the jobs that
    # are red, and those that passed, where the fake's `test` and `lint` won't do.
    @tried = { BRANCH => [attempted(TRY, PASSED, Cutter::BuildCop::Attempt.new(*attempt))] }
    hold(jobs: { 2 => [TEST], TRY => red })
    hold(passed: { TRY => passed }) if passed
  end
end
