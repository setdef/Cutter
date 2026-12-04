# frozen_string_literal: true

require_relative "../unusable_settings"
require_relative "watch"

module Cutter
  module BuildCop
    class Watched
      def initialize(inputs, now)
        @inputs = inputs
        @now = now
      end

      def reading(github)
        read = @inputs.reading(github)
        read.is_a?(UnusableSettings) ? read : Watched.new(read, @now)
      end

      def runs(github) = @inputs.workflows.started(github, [@inputs.since, @now - Watch::AGE].max, @inputs.guarded)
    end
  end
end
