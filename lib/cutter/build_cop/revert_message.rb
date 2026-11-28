# frozen_string_literal: true

module Cutter
  module BuildCop
    class RevertMessage
      def initialize(commit, failure)
        @commit = commit
        @failure = failure
      end

      def to_s
        "revert: #{@commit.subject}\n\nThis reverts commit #{@commit.sha}.\n\n" \
          "Failed jobs, in #{@failure.run.url}:\n\n#{@failure.red_jobs.lines}"
      end
    end
  end
end
