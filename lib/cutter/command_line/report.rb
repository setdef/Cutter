# frozen_string_literal: true

require_relative "printable"

module Cutter
  module CommandLine
    class Report
      def self.count(number, noun) = "#{number} #{noun}#{'s' unless number == 1}"

      def initialize(findings, files, places = nil)
        @findings = findings
        @files = files
        @places = places
      end

      def places = @places.to_a.map(&:to_s)

      # @dynamic findings
      attr_reader :findings

      def status = @findings.empty? ? 0 : 1

      def to_h = { files: @files, problems: @findings.map(&:to_h), places: @places&.map(&:to_h) }

      def summary
        return "No problems in #{@files.map { Printable.name(it) }.join(', ')}." if @findings.empty?

        "#{Report.count(@findings.size, 'problem')} in #{Report.count(@findings.map(&:file).uniq.size, 'file')}."
      end
    end
  end
end
