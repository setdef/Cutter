# frozen_string_literal: true

require "open3"
require "tmpdir"
require_relative "../runner_log"

module Cutter
  module PyPI
    class Program
      # What uv does without: the settings of the computer and of a project,
      # the ways to find a login, and the attestations that Cutter never makes.
      ALONE = %w[--no-config --no-progress --color never --keyring-provider disabled --trusted-publishing never
                 --no-attestations].freeze
      # uv ends what it says with the last cause of a failure.
      CAUSE = /^\s*cause: (?:Server returned status code [^.]*\. Server says: )?(.*)$/
      TITLE = %r{<title>(.*?)</title>}
      # The most of uv's words a message holds.
      SAID = 300

      def self.verdict(said, status)
        return if status.success?

        cause = said.scan(CAUSE).flatten.last
        return "uv publish ended with #{status.exitstatus.inspect}" unless cause

        # A server may answer with a page, whose title says what is wrong.
        (cause[TITLE, 1] || cause)[0, SAID]
      end

      def initialize(url, variables, log)
        @url = url
        @variables = variables
        @log = log
      end

      def check(wheel)
        problem = run({}, ["--dry-run", wheel.path])
        "uv can't read #{wheel}: #{problem}" if problem
      end

      def publish(wheel, token)
        # uv takes a token from an option, which every user of the computer
        # sees, or from this variable, which only uv gets.
        problem = run({ "UV_PUBLISH_TOKEN" => token }, [wheel.path])
        "PyPI didn't take #{wheel}: #{problem}" if problem
      end

      private

      def run(secret, words)
        @log.puts "Cutter: uv publish #{words.join(' ')}, to #{@url}"
        out, status = Dir.mktmpdir do |cache|
          Open3.capture2e(@variables.merge(secret), "uv", "publish", *words, "--publish-url", @url, "--cache-dir",
                          cache, *ALONE)
        end
        RunnerLog.new(@log).puts(out)
        Program.verdict(out, status)
      end
    end
  end
end
