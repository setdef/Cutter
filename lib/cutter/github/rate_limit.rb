# frozen_string_literal: true

module Cutter
  module GitHub
    class RateLimit
      STATUSES = [403, 429].freeze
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

      private

      def marked? = @response["x-ratelimit-remaining"] == "0" || @response.key?("retry-after")
    end
  end
end
