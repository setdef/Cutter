# frozen_string_literal: true

require "json"
require "open3"
require "tmpdir"
require_relative "../runner_log"

module Cutter
  module Npm
    class Program
      # npm waits this many milliseconds for an answer, and tries once more.
      LIMITS = %w[--fetch-timeout 120000 --fetch-retries 1].freeze
      # The most of npm's words a message holds.
      SAID = 300

      def self.verdict(out, status)
        return if status.success?

        words = said(out)
        words.empty? ? "npm publish ended with #{status.exitstatus.inspect}" : "npm publish failed: #{words}"
      end

      def self.said(out)
        error = JSON.parse(out)["error"] || {}
        error["summary"].to_s.lines.first.to_s.strip[0, SAID].to_s
      rescue JSON::ParserError
        ""
      end

      def self.alone(home)
        # The folder is empty, so npm reads no settings but its options: not
        # the computer's, and not a project's.
        ["--prefix", home, "--userconfig", "#{home}/user", "--globalconfig", "#{home}/global", "--cache",
         "#{home}/cache"]
      end

      def initialize(url, variables, log)
        @url = url
        @variables = variables
        @log = log
      end

      def publish(package, tag)
        @log.puts "Cutter: npm publish #{package} --tag #{tag}, to #{@url}"
        out, status = run(["npm", "publish", package.path, "--tag", tag, "--registry", @url, "--json",
                           "--ignore-scripts", *LIMITS])
        Program.verdict(out, status)
      end

      private

      def run(words)
        out, err, status = Dir.mktmpdir { Open3.capture3(@variables, *words, *Program.alone(it)) }
        RunnerLog.new(@log).puts(err)
        [out, status]
      end
    end
  end
end
