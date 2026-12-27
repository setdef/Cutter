# frozen_string_literal: true

require_relative "../github/error"
require_relative "changes"
require_relative "failure"
require_relative "listing"

module Cutter
  module Issues
    class Desk
      def initialize(tracker, run, step, failure = Failure)
        @tracker = tracker
        @step = step
        @failure = failure
        @changes = Changes.new(tracker, run, step)
      end

      def settle(concerns, cleared, _status)
        # A run with nothing to file or close reads no issues.
        (concerns + cleared).empty? ? 0 : tell(concerns, cleared)
      end

      private

      def tell(concerns, cleared)
        open = Listing.new(@tracker.open_issues)
        # What the run found gone in one place and met in another isn't gone.
        clear(open, cleared, concerns.map(&:marker))
        # Cutter files an issue for each concern, so a person hears of it and the run needn't fail.
        concerns.map { file(it, open) }.max.to_i
      rescue GitHub::Error
        failed.after(concerns)
      end

      def clear(open, cleared, met)
        open.each_about(cleared) { |issue| @changes.close(issue) if met.none? { issue.for?(it) } }
      end

      def file(concern, open)
        issue = open.about(concern.marker)
        issue ? @changes.update(issue, concern) : @changes.create(concern)
      rescue GitHub::Error
        failed.untold
      end

      def failed = @failure.new(@step, GitHub::Error.caught)
    end
  end
end
