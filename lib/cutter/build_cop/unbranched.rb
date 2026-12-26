# frozen_string_literal: true

require_relative "instead"
require_relative "report"
require_relative "verbatim"

module Cutter
  module BuildCop
    class Unbranched
      def initialize(failure, trial)
        @failure = failure
        @branch = trial.branch
      end

      def instead(error)
        # GitHub refuses other branches for the caller's setup, in every run.
        barrier = @branch.barrier
        Instead.new(report(barrier, error)) if barrier && error.forbidden? && !@failure.workflow_files.changeable?
      end

      private

      def report(barrier, error)
        red = @failure.shown_branch
        Report.new(@failure, "To find the commit that broke #{red}, the build cop needs #{@branch.shown}. " \
                             "#{barrier}, so that branch holds a workflow file that #{red} doesn't, and it takes a " \
                             "GitHub App to make it: #{Verbatim.new(error.to_s)}.")
      end
    end
  end
end
