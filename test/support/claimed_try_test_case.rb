# frozen_string_literal: true

require "support/build_cop_command_test_case"

class ClaimedTryTestCase < BuildCopCommandTestCase
  # release/1.0 was cut at PASSED. On trunk, the commit after PASSED was flaky,
  # and trunk is green. On release/1.0, BROKE broke the branch, and the build
  # cop waits for the try of PASSED, the commit before it.
  FLAKY = commit("flaky on trunk")
  TRY = "bisect/#{PASSED.sha}".freeze
  PASS = ci_run(1, PASSED, "success")
  TRUNK = [again(4, FLAKY, "success"), ci_run(3, PASSED, "success")].freeze

  def initialize(name)
    super
    hold(trunk: [PASSED, BROKE], branches: [TRY], passed: { 9 => [] },
         attempts: [2, 4].to_h { [[it, 1], Cutter::BuildCop::Attempt.new(1, "failure")] })
  end

  private

  def release(run) = runs_on("release/1.0" => [run, PASS], "trunk" => TRUNK, TRY => [ci_run(9, PASSED, nil)])

  def changes(inputs = {})
    # What a run of the build cop changes on GitHub.
    command({ "CUTTER_REVERT" => "true", **inputs })
    github.changes
  end
end
