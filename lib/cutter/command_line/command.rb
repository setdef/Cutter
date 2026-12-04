# frozen_string_literal: true

require_relative "topic"

module Cutter
  module CommandLine
    class Command < Topic
      def initialize(usage, summary, about, runner)
        super(usage, summary, about)
        @runner = runner
      end

      def run(operands, options, console) = @runner.new(operands, options, console).answer
    end
  end
end
