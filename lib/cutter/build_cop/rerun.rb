# frozen_string_literal: true

require_relative "decision"

module Cutter
  module BuildCop
    class Rerun < Decision
      def action = "rerun"

      def summary
        said("A failed job could be flaky, so the build cop runs its failed jobs again, once: #{failure.red_jobs}.")
      end

      def take(hands) = hands.rerun(failure.run)
    end
  end
end
