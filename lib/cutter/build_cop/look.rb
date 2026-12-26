# frozen_string_literal: true

require_relative "rerun"

module Cutter
  module BuildCop
    class Look < Rerun
      def summary
        said("The failure may have ended, so the build cop #{looking}.")
      end

      private

      def looking = "runs the failed jobs here again: #{failure.red_jobs}"
    end
  end
end
