# frozen_string_literal: true

module Cutter
  module RecipesAccount
    class Bounded
      def initialize(process, seconds)
        @process = process
        @seconds = seconds
      end

      def succeeded?
        @process.join(@seconds)
        Process.kill(:KILL, @process.pid) if @process.alive?
        @process.value.success? || false
      end
    end
  end
end
