# frozen_string_literal: true

require_relative "cut_candidate"
require_relative "new_cut"
require_relative "preview_inputs"

module Cutter
  class RunCut
    def initialize(env, github, branch_hold)
      @env = env
      @github = github
      @branch_hold = branch_hold
      @cut = NewCut.new(github, ran, env.settings.packages)
    end

    def candidates(step) = unheld(previewed, step)

    def commit(candidates) = (@cut.of(candidates, previewed) if candidates.any?)

    private

    def previewed
      @previewed ||= PreviewInputs.new(@env, @github).releases.map { CutCandidate.previewed(@github, it) }
    end

    def unheld(candidates, step) = candidates.reject { held?(it, step) }

    def ran = @env.fetch("GITHUB_SHA")

    def held?(candidate, step)
      hold = candidate.held(@branch_hold, @cut.paths)
      # The release job writes the annotation, so that the run has one.
      step.summarize(hold.said.last) if hold
      hold ? true : false
    end
  end
end
