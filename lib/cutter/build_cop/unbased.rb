# frozen_string_literal: true

require_relative "jobs_apart"
require_relative "report"

module Cutter
  module BuildCop
    class Unbased
      def initialize(failure)
        @failure = failure
      end

      def decision
        # A job may have passed in a run that another job failed.
        JobsApart.new(@failure, @failure.last_passes).instead_of(report)
      end

      private

      def report
        Report.new(@failure, "No earlier CI run on #{@failure.shown_branch} passed among the runs the build cop " \
                             "read, so it can't tell which commits this run tested.")
      end
    end
  end
end
