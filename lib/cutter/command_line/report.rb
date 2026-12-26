# frozen_string_literal: true

require_relative "kept_report"
require_relative "printable"

module Cutter
  module CommandLine
    class Report
      def self.count(number, noun) = "#{number} #{noun}#{'s' unless number == 1}"

      def initialize(findings, files, kept = KeptReport.new)
        @findings = findings
        @files = files
        @kept = kept
      end

      def places = @kept.places

      def counts = @kept.counts

      # @dynamic findings
      attr_reader :findings

      def status = @findings.empty? ? 0 : 1

      def to_h = { files: @files, problems: @findings.map(&:to_h), **@kept.to_h }

      def summary
        return "No problems in #{@files.map { Printable.name(it) }.join(', ')}." if @findings.empty?

        "#{Report.count(@findings.size, 'problem')} in #{Report.count(@findings.map(&:file).uniq.size, 'file')}."
      end
    end
  end
end
