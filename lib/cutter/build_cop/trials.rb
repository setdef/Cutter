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

      def branched(suspects)
        [*suspects.map(&:sha), suspects.fetch(0).parent].map { of(it) }.select(&:branched?).map(&:branch)
      end

      private

      def branches = @branches ||= @github.bisect_branches
    end
  end
end
