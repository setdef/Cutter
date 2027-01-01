# frozen_string_literal: true

module Cutter
  module RubyGems
    class PushLimit
      def initialize(registry)
        @registry = registry
        @reached = false
      end

      def reached? = @reached

      def push(bytes)
        answer = @registry.push(bytes)
        # RubyGems.org counts all of a run's pushes together, so what it says
        # of one holds for every file that is left.
        @reached ||= answer.limited?
        answer
      end
    end
  end
end
