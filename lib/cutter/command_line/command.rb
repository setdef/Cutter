# frozen_string_literal: true

require_relative "topic"

module Cutter
  module CommandLine
    class Command < Topic
      def initialize(usage, summary, about, runner, options = [])
        super(usage, summary, about, options)
        @runner = runner
      end

      def run(operands, options, console) = @runner.call(operands, options, console).answer
    end
  end
end
