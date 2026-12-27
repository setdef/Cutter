# frozen_string_literal: true

require "json"
require "open3"
require_relative "../command_line/refusal"
require_relative "bounded"
require_relative "said"

module Cutter
  module RecipesAccount
    class Gh
      # gh asks nothing in the terminal, looks for no newer gh, and goes to
      # github.com, whichever others the person has logged it in to.
      VARIABLES = { "GH_PROMPT_DISABLED" => "1", "GH_NO_UPDATE_NOTIFIER" => "1", "GH_HOST" => "github.com",
                    "NO_COLOR" => "1" }.freeze
      # How many seconds gh gets for one request.
      LIMIT = 60
      MISSING = "found no gh; cutter acts on GitHub through it, GitHub's command line: https://cli.github.com"

      # Each stream is read as gh writes it, or a full pipe would hold gh up.
      READING = ->(stream) { Thread.new { stream.read } }

      def self.feed(stdin, input)
        stdin.write(input)
      rescue Errno::EPIPE
        # A gh that ended without reading says why itself.
      ensure
        stdin.close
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

      def run(words, input = "")
        # What goes in on standard input may be a key, so the log never has it.
        @log.puts "Cutter: gh #{words.join(' ')}"
        said([@program, *words], input)
      rescue Errno::ENOENT
        raise CommandLine::Refusal, MISSING
      end

      private

      def said(command, input)
        Open3.popen3(VARIABLES, *command) do |stdin, stdout, stderr, process|
          texts = [stdout, stderr].map(&READING)
          Gh.feed(stdin, input)
          done = Bounded.new(process, @limit).succeeded?
          Said.of(texts, done)
        end
      end
    end
  end
end
