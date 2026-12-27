# frozen_string_literal: true

require_relative "caller_workflow"
require_relative "proof"
require_relative "proving_run"

module Cutter
  class RunProof
    def initialize(env, github, parent)
      @env = env
      @github = github
      @parent = parent
    end

    def of(allowance, timer)
      found = ProvingRun.new(@github, CallerWorkflow.file(@env), @parent).found(timer)
      case found
      when String then Doubt.new(commit, found)
      when ProvingRun::Unrun then written_before(timer)&.under(commit, allowance) || Doubt.new(commit, found.to_s)
      else Proof.new(commit, allowance, found)
      end
    end

    private

    def written_before(timer)
      # The record commit may be on the version commit that the run of that
      # one's parent released, which has no run.
      shown = @github.commit(@parent)
      base = shown.version_base or return
      ProvenClaim.new(@env.merge("GITHUB_SHA" => @parent), @github, base).verdict(shown.cutter, timer)
    end

    def commit = @env.fetch("GITHUB_SHA")
  end
end
