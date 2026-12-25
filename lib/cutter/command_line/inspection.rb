# frozen_string_literal: true

require_relative "changelog_lint"
require_relative "lockfile_lint"
require_relative "report"
require_relative "settings_lint"

module Cutter
  module CommandLine
    class Inspection
      def initialize(root, sources, lockfiles)
        @root = root
        @lockfiles = lockfiles
        @sources = sources
        @linted = nil
      end

      def report
        changelogs = linted.flat_map(&:changelogs).uniq
        Report.new([*settings_problems, *changelogs.flat_map { ChangelogLint.new(@root, it).findings }],
                   [*@sources.flat_map(&:files), *changelogs])
      end

      private

      def settings_problems = linted.flat_map { it.problems(@lockfiles) }

      def linted = @linted ||= @sources.map { SettingsLint.of(it) }
    end
  end
end
