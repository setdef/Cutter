# frozen_string_literal: true

require_relative "branch_hold"
require_relative "cut_candidate"
require_relative "idle_cut"
require_relative "missing_trunk"
require_relative "new_cut"
require_relative "preview_inputs"
require_relative "trial_cut"
require_relative "trigger"

module Cutter
  class RunCut
    def self.of(env, github, checkouts)
      branch = env.fetch("GITHUB_REF_NAME")
      return TrialCut.new(env, github) if branch.start_with?(MissingTrunk::TRIAL)

      notice = Trigger.new(env).notice(env.settings)
      notice ? IdleCut.new(notice) : new(env, github, BranchHold.new(env, github, checkouts))
    end

    def initialize(env, github, branch_hold)
      @env = env
      @github = github
      @branch_hold = branch_hold
    end

    def candidates(step)
      previews = PreviewInputs.new(@env, @github).previews.select(&:releasable)
      previews.map { CutCandidate.previewed(@github, it) }.reject { held?(it, step) }
    end

    def commit(candidates) = (cut.of(candidates) if candidates.any?)

    private

    def cut = @cut ||= NewCut.new(@github, @env.fetch("GITHUB_SHA"), @env.settings.packages)

    def held?(candidate, step)
      hold = candidate.held(@branch_hold, cut.paths)
      # The release job writes the annotation, so that the run has one.
      step.summarize(hold.said.last) if hold
      hold ? true : false
    end
  end
end
