# frozen_string_literal: true

require "English"
require_relative "../github/error"
require_relative "listing"

module Cutter
  module Issues
    class Desk
      # What a run that can't use the issues of its repository says to do.
      GRANT = "grant issues: write to the job that calls this workflow, and turn issues on in the repository's settings"
      UNTOLD = "Cutter can't file an issue for what this run left undone, so the run fails"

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
        # An issue tells a person of each concern, so the run needn't fail.
        concerns.map { file(it, open) }.max.to_i
      rescue GitHub::Error
        unread(concerns)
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
        untold
      end

      def update(issue, concern)
        issue.edit(@tracker, concern.body(@run))
        @step.summarize("Cutter updated #{issue} for a person to act on.")
        0
      rescue GitHub::Error
        # The issue is open, so it tells a person still.
        @step.warning("#{$ERROR_INFO}; Cutter can't update #{issue}, which stays open")
        0
      end

      def close(issue)
        issue.close(@tracker, @run)
        @step.summarize("Cutter closed #{issue}, since this run found the work done or the cause gone.")
      rescue GitHub::Error
        @step.warning("#{$ERROR_INFO}; Cutter can't close #{issue}, and a later run tries again")
      end

      def unread(concerns)
        return untold unless concerns.empty?

        # With nothing to file, a run that can't read its issues has only
        # issues to close, which a later run closes as well.
        @step.warning("#{$ERROR_INFO}; Cutter can't read its issues to close any; #{GRANT}")
        0
      end

      def untold
        # The run fails, so that what it left undone isn't lost.
        @step.error("#{$ERROR_INFO}; #{UNTOLD}; #{GRANT}")
        1
      end
    end
  end
end
