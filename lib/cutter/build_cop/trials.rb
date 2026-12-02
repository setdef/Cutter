# frozen_string_literal: true

require_relative "trial"

module Cutter
  module BuildCop
    class Trials
      def initialize(runs, github)
        @runs = runs
        @github = github
      end

      def of(commit)
        branch = "#{Trial::PREFIX}#{commit}"
        Trial.new(commit, @runs.fetch(branch, []), branched: branches.include?(branch))
      end

      def branched(commits) = commits.map { of(it) }.select(&:branched?).map(&:branch)

      private

      def branches = @branches ||= @github.bisect_branches
    end
  end
end
