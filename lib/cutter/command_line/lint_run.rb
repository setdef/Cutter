# frozen_string_literal: true

require_relative "inspection"
require_relative "repository"
require_relative "settings_sources"
require_relative "formats"

module Cutter
  module CommandLine
    class LintRun
      def initialize(operands, options, console)
        @operands = operands
        @options = options
        @console = console
        @root = nil
      end

      def answer
        report = Inspection.new(root, sources).report
        Formats::ALL.fetch(@options.format).new(@console.out, @options.quiet?).write(report)
        report.status
      end

      private

      def root = @root ||= Repository.new(@options.directory, @console.trace(@options)).root

      def sources
        named = [*@options.config_files, *@operands]
        named.empty? ? [SettingsSources.at(root)] : SettingsSources.named(named, @options.directory, @console.input)
      end
    end
  end
end
