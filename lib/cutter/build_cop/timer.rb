# frozen_string_literal: true

module Cutter
  module BuildCop
    class Timer
      def initialize(seconds)
        @deadline = Time.now + seconds
      end

      def over? = Time.now >= @deadline

      def pause(seconds)
        sleep(seconds)
        nil
      end
    end
  end
end
