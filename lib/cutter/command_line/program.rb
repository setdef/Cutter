# frozen_string_literal: true

require "English"
require_relative "../npm_account/channel"
require_relative "../pypi_account/channel"
require_relative "../recipes_account/channel"
require_relative "../recipes_account/homebrew"
require_relative "../recipes_account/scoop"
require_relative "../winget_account/channel"
require_relative "connect"
require_relative "console"
require_relative "dispatch"
require_relative "init"
require_relative "lint"
require_relative "links"
require_relative "refusal"
require_relative "rubygems_channel"
require_relative "words"

module Cutter
  module CommandLine
    class Program
      # What a shell reports for a program that SIGINT ended: 128 and the
      # signal's number, 2.
      INTERRUPTED = 130

      # What a shell reports for a program that SIGPIPE ended: 128 and the
      # signal's number, 13. A reader that stops reading, as `head -1` does,
      # ends git, grep, and a Ruby script that writes on, that way.
      PIPE_CLOSED = 141

      COMMANDS = {
        "connect" => Connect.new({ "homebrew" => RecipesAccount::Channel.new(RecipesAccount::HOMEBREW),
                                   "npm" => NpmAccount::Channel.new, "pypi" => PyPIAccount::Channel.new,
                                   "rubygems" => RubyGemsChannel.new,
                                   "scoop" => RecipesAccount::Channel.new(RecipesAccount::SCOOP),
                                   "winget" => WinGetAccount::Channel.new }),
        "init" => Init.new, "lint" => Lint.new
      }.freeze

      def initialize(env, out, err, input, commands: COMMANDS)
        @console = Console.new(env, out, err, input)
        @commands = commands
      end

      def run(words) = answer(words, Words.new(words))

      private

      def answer(words, said)
        written(words)
      rescue Refusal
        refused($ERROR_INFO, said)
      rescue Interrupt
        interrupted
      rescue StandardError
        unexpected($ERROR_INFO, said)
      end

      def written(words)
        # The text of a short answer waits in a buffer, so that a closed pipe
        # shows here and not after the program is done: on Windows, a Ruby
        # whose unwritten output met a closed pipe at exit ended with 0.
        Dispatch.new(@console, @commands).answer(words).tap { @console.out.flush }
      rescue Errno::EPIPE
        # The reader has stopped reading, so there is nothing left to say.
        PIPE_CLOSED
      end

      def refused(refusal, said) = refusal.tell(@console.err, prefix(said))

      def interrupted
        @console.err.puts("Interrupted")
        INTERRUPTED
      end

      def unexpected(error, said)
        name = error.class
        return refuse(said, "an unexpected #{name} stopped it; run it again with --debug") unless @console.debug?(said)

        refuse(said, "an unexpected #{name} stopped it; report it, with this trace, on the Cutter forum, #{Links::FORUM}",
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
