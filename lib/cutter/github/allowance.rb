# frozen_string_literal: true

module Cutter
  module GitHub
    class Allowance
      def initialize(left = nil, resets = nil)
        @left = left
        @resets = resets
        @kept = 0
      end

      def note(limit)
        # Some requests, such as a search, have an allowance apart.
        return unless limit.core?

        @left = limit.reached? ? 0 : limit.left || @left
        @resets = limit.resets || @resets
      end

      def keep(requests)
        @kept += requests
        nil
      end

      def covers?(requests) = (left = @left) ? left - @kept >= requests : true

      def to_s = "#{@left} more requests#{@resets&.then { " until #{Time.at(it).utc.strftime('%H:%M')} UTC" }}"
    end
  end
end
