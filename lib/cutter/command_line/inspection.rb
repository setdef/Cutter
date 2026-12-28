# frozen_string_literal: true

require_relative "changelog_lint"
require_relative "report"
require_relative "settings_lint"
require_relative "workflow_calls"
require_relative "workflow_lint"

module Cutter
  module CommandLine
    class Inspection
      def initialize(checkout, sources)
        @checkout = checkout
        @sources = sources
        @linted = nil
        @workflows = nil
      end

      def report
        changelogs = linted.flat_map(&:changelogs).uniq
        findings = changelogs.flat_map { ChangelogLint.new(@checkout.root, it).findings }
        Report.new([*linted.flat_map(&:problems), *findings, *workflow_findings],
                   [*@sources.flat_map(&:files), *changelogs, *workflows.select(&:ours?).map(&:name)], places)
      end

      private

      def linted = @linted ||= @sources.map { SettingsLint.of(it, @checkout) }

      def workflows = @workflows ||= WorkflowCalls.of(@checkout.root, "lint").map { WorkflowLint.new(it) }

      def workflow_findings
        pin = workflows.flat_map(&:pins).first&.pin
        [*workflows.flat_map(&:findings), *workflows.flat_map { it.unlike(pin) }]
      end

      def places = (linted.map(&:kept).flat_map(&:places) if @checkout.every?)
    end
  end
end
