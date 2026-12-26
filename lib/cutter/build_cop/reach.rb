# frozen_string_literal: true

module Cutter
  module BuildCop
    class Reach
      def initialize(files, commits)
        @files = files
        @commits = commits
      end

      def barrier
        # The first commit that changes a workflow file is enough, so the
        # build cop asks for no more commits' files than it needs.
        @barrier ||= @commits.lazy.filter_map { said(it) }.first
      end

      def trials(trials)
        return trials unless barrier

        trials.with_app if @files.changeable?
      end

      private

      def said(commit)
        change = @files.changed(commit)
        "#{commit.short} #{change}" if change
      end
    end
  end
end
