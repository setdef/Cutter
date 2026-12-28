# frozen_string_literal: true

module Cutter
  module RecipesAccount
    class Bounded
      # How many seconds the last words of a program that was ended get.
      GRACE = 1

      # @dynamic ended_after
      attr_reader :ended_after

      def initialize(process, seconds)
        @process = process
        @seconds = seconds
        @ended_after = nil
      end

      def succeeded?
        @process.join(@seconds)
        return @process.value.success? || false unless @process.alive?

        Process.kill(:KILL, @process.pid)
        @ended_after = @seconds
        # The status of a process that Ruby ended says nothing: on Windows
        # it is 0.
        false
      end

      def grace = @ended_after && GRACE
    end
  end
end
