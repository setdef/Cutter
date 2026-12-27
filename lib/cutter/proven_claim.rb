# frozen_string_literal: true

require_relative "commit_allowance"
require_relative "proof"
require_relative "run_proof"
require_relative "tree_change"

module Cutter
  class ProvenClaim
    def initialize(env, github, parent)
      @env = env
      @github = github
      @parent = parent
    end

    def verdict(cutter, timer)
      allowance = CommitAllowance.new(@env, @github, @parent).of(cutter)
      case allowance
      when String then doubt(allowance)
      else judged(allowance, timer)
      end
    end

    private

    def judged(claimed, timer)
      problem = claimed.problem
      return doubt(problem) if problem

      change = TreeChange.between(@github, @parent, commit)
      return doubt("GitHub cut short its listing of the tree of #{commit[0, 7]} or of its parent") unless change

      allowed(claimed.for(change), change, timer)
    end

    def allowed(allowance, change, timer)
      path = change.beyond(allowance)
      return doubt("it changes #{path}, where #{allowance.limit}") if path

      RunProof.new(@env, @github, @parent).of(allowance, timer)
    end

    def doubt(reason) = Doubt.new(commit, reason)

    def commit = @env.fetch("GITHUB_SHA")
  end
end
