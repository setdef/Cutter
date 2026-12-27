# frozen_string_literal: true

require_relative "branch_hold"
require_relative "idle_cut"
require_relative "run_cut"
require_relative "tested_cut"
require_relative "trial_cut"
require_relative "trigger"

module Cutter
  module Cuts
    def self.of(env, github, checkouts)
      return TrialCut.new(env, github) if env.trial?

      settings = env.settings
      notice = Trigger.new(env).notice(settings)
      notice ? IdleCut.new(notice) : kind(settings).new(env, github, BranchHold.new(env, github, checkouts))
    end

    def self.kind(settings) = settings.tag_tested_commits_only? ? TestedCut : RunCut
  end
end
