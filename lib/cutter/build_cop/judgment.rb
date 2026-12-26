# frozen_string_literal: true

require_relative "reruns"

module Cutter
  module BuildCop
    class Judgment
      def initialize(failure)
        @failure = failure
        @guarded = failure.guarded
      end

      def decision
        step = Reruns.new(@failure).decision
        return @guarded.judge(@failure) unless step

        # A rerun of jobs that failed starts beside a try of the commit before.
        step.acts? && @failure.red_jobs.failed.any? ? @guarded.paired(@failure, step) : step
      end
    end
  end
end
