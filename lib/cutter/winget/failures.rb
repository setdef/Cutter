# frozen_string_literal: true

require "time"
require_relative "review"

module Cutter
  module WinGet
    class Failures
      # The first failure and the two that Cutter tries again after.
      MOST = 2

      def initialize(events, since)
        @labeled = events.select { it.fetch("event") == "labeled" && Review::PASSING.match?(it.dig("label", "name")) }
                         .select { Time.iso8601(it.fetch("created_at")) > since }
      end

      def last = @labeled.map { Time.iso8601(it.fetch("created_at")) }.max

      def repeated
        # The bot takes each label away once Cutter writes the request anew.
        @labeled.map { it.dig("label", "name") }.tally.select { |_, times| times > MOST }.keys
      end
    end
  end
end
