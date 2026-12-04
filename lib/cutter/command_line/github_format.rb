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
        # The line names files from the caller's repository, so the runner
        # reads no workflow command in it.
        RunnerLog.new(@out).puts(report.summary) unless @quiet
      end
    end
  end
end
