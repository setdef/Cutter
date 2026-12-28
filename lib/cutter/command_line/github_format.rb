# frozen_string_literal: true

require_relative "../runner_log"

module Cutter
  module CommandLine
    class GitHubFormat
      def initialize(out, quiet, _palette)
        @out = out
        @quiet = quiet
      end

      def write(report)
        report.findings.each { @out.puts(it.annotation) }
        report.places.each { log(it) }
        log(report.summary) unless @quiet
      end

      private

      def log(line)
        # It names files from the caller's repository, so the runner reads no
        # workflow command in it.
        RunnerLog.new(@out).puts(line)
      end
    end
  end
end
