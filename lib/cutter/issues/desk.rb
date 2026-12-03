# frozen_string_literal: true

require "English"
require_relative "../github/error"
require_relative "failure"
require_relative "listing"

module Cutter
  module Issues
    class Desk
      def initialize(tracker, run, step)
        @tracker = tracker
        @run = run
        @step = step
      end

      def settle(concerns, cleared, _status)
        # A run with nothing to file or close reads no issues.
        (concerns + cleared).empty? ? 0 : tell(concerns, cleared)
      end

      private

      def tell(concerns, cleared)
        open = Listing.new(@tracker.open_issues)
        clear(open, cleared)
        # Cutter files an issue for each concern, so a person hears of it and the run needn't fail.
        concerns.map { file(it, open) }.max.to_i
      rescue GitHub::Error
        Failure.new(@step, GitHub::Error.caught).after(concerns)
      end

      def clear(open, cleared) = open.each_about(cleared) { close(it) }

      def file(concern, open)
        issue = open.about(concern.marker)
        issue ? update(issue, concern) : create(concern)
      end

      def create(concern)
        @step.summarize("Cutter filed #{@tracker.file(concern.title, concern.body(@run))} for a person to act on.")
        0
      rescue GitHub::Error
        Failure.new(@step, GitHub::Error.caught).untold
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
