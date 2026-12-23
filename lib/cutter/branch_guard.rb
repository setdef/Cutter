# frozen_string_literal: true

require_relative "branch_failure"
require_relative "git"
require_relative "github/error"
require_relative "hold"

module Cutter
  class BranchGuard
    def initialize(env, step, desk)
      @env = env
      @step = step
      @desk = desk
    end

    def run(github)
      # No commit makes GitHub or git fail, and the build cop reverts one for a
      # red run on a branch, so such a failure holds the release and the run
      # succeeds.
      problem = github.problem
      problem ? settle(Hold.warning(problem)) : yield
    rescue GitHub::Error, GitFailure
      settle(BranchFailure.from(@env).caught)
    end

    private

    def settle(hold)
      hold.tell(@step) { @step.output(published: false, record: false) }
      hold.settle(@desk)
    end
  end
end
