# frozen_string_literal: true

module Cutter
  module BuildCop
    class Leftovers
      def initialize(runs, trials, github)
        @runs = runs
        @trials = trials
        @github = github
      end

      def trials
        # Most branches have none, and then this asks GitHub nothing.
        red = @runs.newest_red if @trials.any?
        pass = @runs.pass_before(red) if red
        red && pass ? between(pass.commit, red.commit) : []
      end

      private

      def between(pass, red) = @trials.left([pass, *@github.commits(pass, red).map(&:sha)])
    end
  end
end
