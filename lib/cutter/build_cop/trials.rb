# frozen_string_literal: true

require_relative "trial"
require_relative "trial_branch"
require_relative "tries"

module Cutter
  module BuildCop
    class Trials
      def initialize(runs, github, followed, kind = TrialBranch)
        @runs = runs
        @github = github
        @followed = followed
        @kind = kind
      end

      def with_app = Trials.new(@runs, @github, @followed, TrialBranch::WithApp)

      def of(commit)
        name = TrialBranch.name(commit)
        branch = @kind.new(commit, branches.include?(name))
        Trial.new(branch, Tries.new(@runs.fetch(name, []), @followed.label), @followed.workflow)
      end

      def any? = @runs.keys.any? { it.start_with?(TrialBranch::PREFIX) }

      def left(commits) = commits.uniq.map { of(it) }.select(&:left?)

      private

      def branches = @branches ||= @github.bisect_branches
    end
  end
end
