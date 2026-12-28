# frozen_string_literal: true

require_relative "branch_failure"

module Cutter
  class WriteCheck
    def initialize(env, github, branch_hold)
      @env = env
      @github = github
      @branch_hold = branch_hold
    end

    def hold(write)
      BranchFailure.from(@env).guarding do
        write.held(@env.fetch("GITHUB_SHA"), @github) || write.reverted(@branch_hold)
      end
    end
  end
end
