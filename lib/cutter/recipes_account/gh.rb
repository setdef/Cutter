# frozen_string_literal: true

require "English"
require "json"
require "open3"
require_relative "../command_line/refusal"
require_relative "bounded"
require_relative "said"
require_relative "stream_text"

module Cutter
  module RecipesAccount
    class Gh
      class Missing < CommandLine::Refusal; end

      # gh asks nothing in the terminal, looks for no newer gh, and goes to
      # github.com, whichever others the person has logged it in to.
      VARIABLES = { "GH_PROMPT_DISABLED" => "1", "GH_NO_UPDATE_NOTIFIER" => "1", "GH_HOST" => "github.com",
                    "NO_COLOR" => "1" }.freeze
      # How many seconds gh gets for one request, and for a download.
      LIMIT = 60
      DOWNLOAD = 300
      MISSING = "found no gh; cutter acts on GitHub through it, GitHub's command line: https://cli.github.com"

      def self.feed(stdin, input)
        stdin.write(input)
      rescue Errno::EPIPE
        # A gh that ended without reading says why itself.
      ensure
        stdin.close
      end

      def self.said(command, input, limit)
        Open3.popen3(VARIABLES, *command) do |stdin, stdout, stderr, process|
          texts = [stdout, stderr].map { StreamText.new(it) }
          Gh.feed(stdin, input)
          Said.of(texts, Bounded.new(process, limit))
        end
      end

      def initialize(log, program: "gh", limit: LIMIT)
        @log = log
        @program = program
        @limit = limit
      end

      def api(method, path, body = nil)
        words = ["api", "--method", method, path]
        body ? run([*words, "--input", "-"], JSON.generate(body)) : run(words)
      end

      def run(words, input = "", limit: @limit)
        # What goes in on standard input may be a key, so the log never has it.
        @log.puts "Cutter: gh #{words.join(' ')}"
        Gh.said([@program, *words], input, limit)
      rescue Errno::ENOENT
        raise Missing, MISSING
      rescue Errno::EACCES
        raise CommandLine::Refusal, "can't run gh: #{$ERROR_INFO}"
      end
    end
  end
end
