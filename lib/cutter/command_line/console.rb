# frozen_string_literal: true

require "stringio"

module Cutter
  module CommandLine
    class Console
      def initialize(env, out, err, input)
        @env = env
        @out = out
        @err = err
        @input = input
      end

      # @dynamic out, err, input
      attr_reader :out, :err, :input

      def debug?(asks)
        # `DEBUG` asks for what --debug shows, as many programs read it,
        # unless it is empty.
        asks.debug? || !@env["DEBUG"].to_s.empty?
      end

      def trace(asks) = debug?(asks) ? @err : StringIO.new
    end
  end
end
