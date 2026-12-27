# frozen_string_literal: true

module Cutter
  module NpmAccount
    class Reason
      # What stands for a reason that npm doesn't give.
      SILENT = "npm failed, and didn't say why"
      # The lines of npm's standard error that give no reason.
      ASIDE = /\A(?:npm (?:warn|notice)\b|npm error (?:code|errno|syscall|A complete log)\b)/
      # The most of npm's words a message holds.
      LIMIT = 300

      def initialize(summary, err)
        # An npm that fails before it can write JSON says why on standard
        # error alone.
        @lines = [*summary.lines.first, *err.lines.grep_v(ASIDE)]
      end

      def to_s
        said = @lines.map { it.delete_prefix("npm error").strip }.find { !it.empty? }
        said ? "npm says: #{said[0, LIMIT]}" : SILENT
      end
    end
  end
end
