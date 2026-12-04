# frozen_string_literal: true

require "English"
require_relative "console"
require_relative "dispatch"
require_relative "lint"
require_relative "manual"
require_relative "refusal"
require_relative "words"

module Cutter
  module CommandLine
    class Program
      # What a shell reports for a program that SIGINT ended: 128 and the
      # signal's number, 2.
      INTERRUPTED = 130

      COMMANDS = { "lint" => Lint.new }.freeze

      def initialize(env, out, err, input, commands: COMMANDS)
        @console = Console.new(env, out, err, input)
        @commands = commands
      end

      def run(words)
        Dispatch.new(@console, @commands).answer(words)
      rescue Refusal
        refuse("cutter: #{$ERROR_INFO}")
      rescue Interrupt
        interrupted
      rescue StandardError
        unexpected($ERROR_INFO, Words.new(words))
      end

      private

      def interrupted
        @console.err.puts("Interrupted")
        INTERRUPTED
      end

      def unexpected(error, words)
        name = error.class
        return refuse("cutter: an unexpected #{name} stopped it; run it again with --debug") unless
          @console.debug?(words)

        refuse("cutter: an unexpected #{name} stopped it; report it, with this trace, at #{Manual::ISSUES}",
               *[error].compact.map { it.full_message(highlight: false) })
      end

      def refuse(*lines)
        @console.err.puts(*lines)
        2
      end
    end
  end
end
