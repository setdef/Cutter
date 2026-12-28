# frozen_string_literal: true

require_relative "../series"
require_relative "standing_version"
require_relative "take_back"
require_relative "take_back_cause"
require_relative "verbatim"

module Cutter
  module BuildCop
    class UntaggedVersion
      def initialize(commit, maker)
        @commit = commit
        @maker = maker
      end

      def decision(github)
        run = @maker.run(github)
        return taken_back(TakeBackCause.gone(@commit)) unless run

        # A run that goes on may still release it.
        @maker.outcome(run, github).step { taken_back(it) } if run.ended?
      end

      def report(_github)
        # What becomes of it is decided before anything else.
        nil
      end

      def taken_back(cause)
        step = TakeBack.new(@maker.branch, @commit, cause, @maker.clone)
        conflicts = step.conflicts
        conflicts.empty? ? step : conflicting(conflicts, cause)
      end

      private

      def conflicting(paths, cause)
        shown = Series.new(paths.map { Verbatim.new(it).to_s })
        StandingVersion.new(@maker.branch, @commit, cause.run,
                            "#{StandingVersion.named(@commit)} has to go, and its revert conflicts in #{shown}: " \
                            "revert it yourself. #{cause.why}")
      end
    end
  end
end
