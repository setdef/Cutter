# frozen_string_literal: true

module Cutter
  module BuildCop
    class RedJob
      def initialize(name, runner:)
        @name = name
        @runner = runner
      end

      def runnerless? = !@runner

      def to_s = @name
    end
  end
end
