# frozen_string_literal: true

require_relative "watch"

module Cutter
  module BuildCop
    class Watched
      def initialize(inputs, now)
        @inputs = inputs
        @now = now
      end

      def reading(github) = Watched.new(@inputs.reading(github), @now)

      def problem = @inputs.problem

      def runs(github) = @inputs.workflows.started(github, [@inputs.since, @now - Watch::AGE].max, @inputs.guarded)
    end
  end
end
