# frozen_string_literal: true

require "io/console"
require_relative "refusal"

module Cutter
  module CommandLine
    class Prompt
      def initialize(console)
        @err = console.err
        @input = console.input
      end

      def check(needed)
        raise Refusal, "it asks for #{needed}, and standard input is no terminal; run it in one" unless @input.tty?
      end

      def line(question) = answered(question) { @input.gets }

      def secret(question)
        # io/console shows nothing of what a person types meanwhile, turns the
        # echo on again after an interrupt too, and ends the line itself.
        answered(question) { @input.getpass }
      end

      private

      def answered(question)
        @err.print(question)
        yield&.chomp || ended
      end

      def ended
        # The person's line never ended, so the refusal starts one of its own.
        @err.puts
        raise Refusal, "it got no answer"
      end
    end
  end
end
