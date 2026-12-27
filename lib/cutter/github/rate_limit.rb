# frozen_string_literal: true

module Cutter
  module GitHub
    class RateLimit
      STATUSES = [403, 429].freeze
      # The kind of requests that GitHub counts together with most others.
      CORE = "core"
      SAID = /\brate limit\b/i

      def initialize(response)
        @response = response
      end

      def reached?
        # GitHub answers a rate limit with 403 as well as 429, and says so in
        # these headers: always for a primary limit, and at times for a
        # secondary one, which only its message tells otherwise. It clears
        # with time, so it is no failure to repeat. Another status with the
        # same headers is no rate limit, as when the request took the last of
        # the quota and was refused for its own sake.
        STATUSES.include?(@response.code.to_i) && (marked? || SAID.match?(@response.body.to_s))
      end

      def core? = @response.fetch("x-ratelimit-resource", CORE) == CORE

      def left = number("x-ratelimit-remaining")

      def resets = number("x-ratelimit-reset")

      def seconds(now)
        # In the order that GitHub asks for. It gives no time for some
        # secondary limits, and then the reset is that of the primary one.
        after || ([resets.to_i - now.to_i, 0].max + 1 if spent? && resets)
      end

      private

      def marked? = spent? || @response.key?("retry-after")

      def after = number("retry-after")

      def spent? = @response["x-ratelimit-remaining"] == "0"

      def number(header) = @response[header]&.then { Integer(it, 10, exception: false) }
    end
  end
end
