# frozen_string_literal: true

require "English"
require_relative "../github/error"

module Cutter
  module Issues
    class Changes
      def initialize(tracker, run, step)
        @tracker = tracker
        @run = run
        @step = step
      end

      def create(concern)
        @step.summarize("Cutter filed #{@tracker.file(concern.title, concern.body(@run))} for a person to act on.")
        0
      end

      def update(issue, concern)
        issue.edit(@tracker, concern.body(@run))
        @step.summarize("Cutter updated #{issue} for a person to act on.")
        0
      rescue GitHub::Error
        # The issue is open, so a person can read it still.
        @step.warning("#{$ERROR_INFO}; Cutter can't update #{issue}, which stays open")
        0
      end

      def close(issue)
        issue.close(@tracker, @run)
        @step.summarize("Cutter closed #{issue}, since this run found the work done or the cause gone.")
      rescue GitHub::Error
        @step.warning("#{$ERROR_INFO}; Cutter can't close #{issue}, and a later run tries again")
      end
    end
  end
end
