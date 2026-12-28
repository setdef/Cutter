# frozen_string_literal: true

module Cutter
  module CommandLine
    class TextFormat
      # The style of the line that sums up the answer, by the exit status.
      SUMMARY = { 0 => :green, 1 => :red }.freeze

      def initialize(out, quiet, palette)
        @out = out
        @quiet = quiet
        @palette = palette
      end

      def write(report)
        [*report.findings.map { it.line(@palette) }, *report.places].each { @out.puts(it) }
        summarize(report) unless @quiet
      end

      private

      def summarize(report)
        report.counts.each { @out.puts(it) }
        @out.puts(@palette.paint(report.summary, SUMMARY.fetch(report.status)))
      end
    end
  end
end
