# frozen_string_literal: true

module Cutter
  module GitHub
    class RateLimit
      def initialize(response)
        @response = response
      end

      def reached?
        # GitHub answers a rate limit with 403 as well as 429, and says so in
        # these headers: always for a primary limit, and at times for a
        # secondary one. It clears with time, so it is no failure to repeat.
        @response["x-ratelimit-remaining"] == "0" || @response.key?("retry-after")
      end
    end
  end
end
