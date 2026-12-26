# frozen_string_literal: true

require_relative "workflow_change"

module Cutter
  module BuildCop
    class WorkflowFiles
      # Matches the path of a workflow file, which GitHub may refuse a push
      # made with the run's token to change.
      PATH = %r{\A\.github/workflows/}

      def initialize(github)
        @github = github
      end

      def changed(commit)
        files = @github.changed_files(commit.sha)
        path = files.paths.find { PATH.match?(it) }
        return WorkflowChange.new(path) if path

        # A list at GitHub's limit can't rule a workflow file out, and only a
        # commit that counts as a change may get the App's token once GitHub
        # refuses the run's.
        WorkflowChange::Unlisted.new if files.at_limit?
      end

      def changeable? = @github.app?
    end
  end
end
