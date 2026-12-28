# frozen_string_literal: true

require_relative "changelog_lint"
require_relative "report"
require_relative "settings_lint"
require_relative "workflows_lint"

module Cutter
  module CommandLine
    class Inspection
      def initialize(checkout, sources)
        @checkout = checkout
        @sources = sources
        @linted = nil
      end

      def report
        workflows = WorkflowsLint.new(@checkout.root)
        Report.new([*linted.flat_map(&:problems), *changelog_findings, *workflows.findings],
                   [*@sources.flat_map(&:files), *changelogs, *workflows.names], places)
      end

      private

      def linted = @linted ||= @sources.map { SettingsLint.of(it, @checkout) }

      def changelogs = linted.flat_map(&:changelogs).uniq

      def changelog_findings = changelogs.flat_map { ChangelogLint.new(@checkout.root, it).findings }

      def places = (linted.map(&:kept).flat_map(&:places) if @checkout.every?)
    end
  end
end
