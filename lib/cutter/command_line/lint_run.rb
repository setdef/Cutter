# frozen_string_literal: true

require_relative "inspection"
require_relative "local_checkout"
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
        @repository = nil
      end

      def answer
        report = Inspection.new(LocalCheckout.new(repository, @options.places?), sources(repository.root)).report
        out = @console.out
        Formats::ALL.fetch(@options.format).new(out, @options.quiet?, @console.palette(out, @options)).write(report)
        report.status
      end

      private

      def repository = @repository ||= Repository.new(@options.directory, @console.trace(@options), "lint")

      def sources(root)
        named = [*@options.config_files, *@operands]
        named.empty? ? [SettingsSources.at(root)] : SettingsSources.named(named, @options.directory, @console.input)
      end
    end
  end
end
