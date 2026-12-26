# frozen_string_literal: true

require_relative "alone"
require_relative "culprit"
require_relative "blame"
require_relative "reach"
require_relative "retrial"
require_relative "tidied"

module Cutter
  module BuildCop
    class Sole
      def initialize(failure, blame, before)
        @failure = failure
        @blame = blame
        @before = before
      end

      def decision
        # No try repeats a run that never started, so that run alone judges
        # its commit.
        return Culprit.new(@failure, @blame).decision unless @failure.red_jobs.started?

        tried = @failure.tried(trial)
        Tidied.pending(Retrial.new(@failure, Alone.new(@failure, @blame, trial), tried).decision, tried.surplus)
      end

      private

      def trial = @trial ||= Reach.of(@failure, [@blame.commit]).trials(@failure.guarded.trials).of(@before)
    end
  end
end
