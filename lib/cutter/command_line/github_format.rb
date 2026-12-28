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
        log(report.places)
        log([*report.counts, report.summary]) unless @quiet
      end

      private

      def log(lines)
        # The lines name files from the caller's repository, so the runner
        # reads no workflow command in them.
        lines.each { RunnerLog.new(@out).puts(it) }
      end
    end
  end
end
