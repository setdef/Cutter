# frozen_string_literal: true

module Cutter
  module BuildCop
    class Reach
      def self.of(failure, commits) = new(failure.workflow_files, [*commits, *failure.later])

      def initialize(files, commits)
        @files = files
        @commits = commits
      end

      def trials(trials)
        found = barrier
        found ? trials.barred(found, @files.changeable?) : trials
      end

      private

      def barrier
        # The first commit that changes a workflow file is enough, so the
        # build cop asks for no more commits' files than it needs.
        @commits.lazy.filter_map { said(it) }.first
      end

      def said(commit)
        change = @files.changed(commit)
        "#{commit.short} #{change}" if change
      end
    end
  end
end
