# frozen_string_literal: true

module Cutter
  module CommandLine
    class TextFormat
      def initialize(out, quiet)
        @out = out
        @quiet = quiet
      end

      def write(report)
        report.findings.each { @out.puts(it) }
        @out.puts(report.summary) unless @quiet
      end
    end
  end
end
