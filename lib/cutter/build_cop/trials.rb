# frozen_string_literal: true

require_relative "trial"
require_relative "trial_branch"
require_relative "tries"

module Cutter
  module BuildCop
    class Trials
      def initialize(runs, followed, branches, kind = TrialBranch)
        @runs = runs
        @branches = branches
        @followed = followed
        @kind = kind
      end

      def with_app = Trials.new(@runs, @followed, @branches, TrialBranch::WithApp)

      def of(commit)
        tries = Tries.new(@runs.fetch(TrialBranch.name(commit), []), @followed.label)
        Trial.new(@kind.new(commit, @branches), tries, @followed.workflow)
      end

      def any?
        tried = @runs.select { |name, _runs| name.start_with?(TrialBranch::PREFIX) }
        tried.any? && (@branches.any? || !tried.values.flatten.all?(&:ended?))
      end

      def left(commits) = commits.uniq.map { of(it) }.select(&:left?)
    end
  end
end
