# frozen_string_literal: true

module Cutter
  module BuildCop
    class WorkflowFiles
      # Matches the path of a workflow file, which GitHub refuses a push made
      # with the run's token to change.
      PATH = %r{\A\.github/workflows/}

      def initialize(github)
        @github = github
      end

      def changed(commit) = @github.changed_files(commit.sha).paths.find { PATH.match?(it) }

      def changeable? = @github.app?
    end
  end
end
