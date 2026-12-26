# frozen_string_literal: true

require_relative "halving"

module Cutter
  module BuildCop
    class Judge
      def initialize(failure, suspects, trials)
        @failure = failure
        @suspects = suspects
        @trials = trials
        @tried = {}
      end

      def step(commit, halving = self.halving, **steps)
        tried = tried(commit)
        steps.fetch(tried.verdict) { return tried.pending(halving) }.call
      end

      def tried(commit) = @tried[commit] ||= @failure.tried(@trials.of(commit))

      def halving(child: nil) = Halving.new(@failure, @suspects, child:)

      def branches = @trials.left([*@suspects.map(&:sha), @suspects.fetch(0).parent])
    end
  end
end
