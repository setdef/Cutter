# frozen_string_literal: true

require_relative "barred_branch"
require_relative "claim"
require_relative "trial"
require_relative "trial_branch"
require_relative "tries"

module Cutter
  module BuildCop
    class Trials
      def initialize(runs, followed, branches, kind = ->(commit, all) { TrialBranch.new(commit, all) })
        @runs = runs
        @branches = branches
        @followed = followed
        @kind = kind
      end

      def barred(barrier, app)
        kind = ->(commit, branches) { BarredBranch.new(commit, branches, barrier, app) }
        Trials.new(@runs, @followed, @branches, kind)
      end

      def of(commit)
        tries = Tries.new(@runs.fetch(TrialBranch.name(commit), []), @followed.label)
        Trial.new(@kind.call(commit, @branches), tries, @followed.workflow)
      end

      def claim(guarded, github) = @branches.claim(guarded.name, Claim.new(guarded, github))

      def any?
        tried = @runs.select { |name, _runs| name.start_with?(TrialBranch::PREFIX) }
        tried.any? && (@branches.any? || !tried.values.flatten.all?(&:ended?))
      end

      def left(commits) = commits.uniq.map { of(it) }.select(&:left?)
    end
  end
end
