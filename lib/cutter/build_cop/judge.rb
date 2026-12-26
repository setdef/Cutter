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

      def idle(commit) = tried(commit).then { it unless it.going? }

      def halving(child: nil, before: nil) = Halving.new(@failure, @suspects, child:, before:)

      def branches = @trials.left([*@suspects.map(&:sha), @suspects.fetch(0).parent])
    end
  end
end
