# frozen_string_literal: true

require_relative "changelog_lint"
require_relative "kept_report"
require_relative "report"
require_relative "settings_lint"

module Cutter
  module CommandLine
    class Inspection
      def initialize(checkout, sources)
        @checkout = checkout
        @sources = sources
        @linted = nil
      end

      def report
        changelogs = linted.flat_map(&:changelogs).uniq
        findings = changelogs.flat_map { ChangelogLint.new(@checkout.root, it).findings }
        Report.new([*linted.flat_map(&:problems), *findings], [*@sources.flat_map(&:files), *changelogs], kept)
      end

      private

      def linted = @linted ||= @sources.map { SettingsLint.of(it, @checkout) }

      def kept
        kept = linted.map(&:kept)
        KeptReport.new(kept.flat_map(&:counts), (kept.flat_map(&:places) if @checkout.every?))
      end
    end
  end
end
