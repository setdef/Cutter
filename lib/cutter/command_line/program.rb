# frozen_string_literal: true

require "English"
require_relative "console"
require_relative "dispatch"
require_relative "init"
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

      COMMANDS = { "init" => Init.new, "lint" => Lint.new }.freeze

      def initialize(env, out, err, input, commands: COMMANDS)
        @console = Console.new(env, out, err, input)
        @commands = commands
      end

      def run(words) = answer(words, Words.new(words))

      private

      def answer(words, said)
        Dispatch.new(@console, @commands).answer(words)
      rescue Refusal
        refused($ERROR_INFO, said)
      rescue Interrupt
        interrupted
      rescue StandardError
        unexpected($ERROR_INFO, said)
      end

      def refused(refusal, said) = refusal.tell(@console.err, prefix(said))

      def interrupted
        @console.err.puts("Interrupted")
        INTERRUPTED
      end

      def unexpected(error, said)
        name = error.class
        return refuse(said, "an unexpected #{name} stopped it; run it again with --debug") unless @console.debug?(said)

        refuse(said, "an unexpected #{name} stopped it; report it, with this trace, on the Cutter forum, #{Manual::FORUM}",
               *[error].compact.map { it.full_message(highlight: false) })
      end

      def refuse(said, message, *trace)
        @console.err.puts("#{prefix(said)} #{message}", *trace)
        2
      end

      def prefix(said) = @console.palette(@console.err, said).paint("cutter:", :red)
    end
  end
end
