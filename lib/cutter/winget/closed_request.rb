# frozen_string_literal: true

require_relative "again"
require_relative "held"

module Cutter
  module WinGet
    class ClosedRequest
      def initialize(release, history)
        @release = release
        @history = history
        @request = history.fetch(0)
      end

      def verdict
        tag = @release.tag
        # Whoever closed it a second time, or for another reason, meant it.
        return Held.new(tag, ["Microsoft closed #{@request} without taking #{@release.version}"]) unless lapsed_once?

        Again.new(tag, "Microsoft closed #{@request} for want of activity", @request.fate.closed)
      end

      private

      def lapsed_once? = @history.select { it.fate.lapsed_since?(@release.published) } == [@request]
    end
  end
end
