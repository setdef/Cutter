# frozen_string_literal: true

module Cutter
  module GitHub
    class Waits
      # The seconds that a run waits for GitHub's limits in all. A job that
      # waited out the hour would hold a runner and the releases' concurrency
      # group all that time, where the build cop runs a stopped job again.
      LIMIT = 300
      # The seconds of the first wait where GitHub gives no time.
      MINUTE = 60

      def initialize(clock: Time, wait: ->(seconds) { sleep(seconds) })
        @clock = clock
        @wait = wait
        @left = LIMIT
        @unsaid = MINUTE
      end

      def over?(limit, log)
        return false unless limit.reached?

        seconds = limit.seconds(@clock.now) || unsaid
        return false if seconds > @left

        spend(seconds, log)
        true
      end

      private

      def unsaid
        # GitHub asks for a longer wait each time.
        @unsaid.tap { @unsaid *= 2 }
      end

      def spend(seconds, log)
        log.puts "Cutter: GitHub refused that request for a rate limit, so Cutter waits #{seconds} seconds and " \
                 "repeats it"
        @wait.call(seconds)
        @left -= seconds
      end
    end
  end
end
