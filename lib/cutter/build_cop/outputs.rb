# frozen_string_literal: true

module Cutter
  module BuildCop
    class Outputs
      def initialize(decisions)
        @decisions = decisions
      end

      def to_h
        # A step that acts on GitHub is what the run did, even when an earlier
        # step only reports.
        step = acting || @decisions.find { it.action != "none" }
        { action: step&.action || "none", commit: step&.commit.to_s, run: step&.run.to_s }
      end

      private

      def acting = @decisions.find(&:acts?)
    end
  end
end
