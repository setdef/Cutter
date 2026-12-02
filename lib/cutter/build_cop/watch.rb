# frozen_string_literal: true

module Cutter
  module BuildCop
    class Watch
      # A minute between looks keeps a watch of an hour-long run to 60
      # requests, of the 1,000 an hour GitHub allows a repository's tokens.
      INTERVAL = 60
      # A watch ends within the job's hour, and the run it starts watches on.
      LIMIT = 50 * 60

      def initialize(runs, timer)
        @runs = runs
        @timer = timer
      end

      def ended(github)
        until (run = @runs.find { github.ended?(it.id) }) || @timer.over?
          @timer.pause(INTERVAL)
        end
        run
      end
    end
  end
end
