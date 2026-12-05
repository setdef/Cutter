# frozen_string_literal: true

module Cutter
  module BuildCop
    class RevertMessage
      def initialize(commit, failure)
        @commit = commit
        @failure = failure
      end

      def to_s
        jobs = @failure.red_jobs.listed(@failure.run.url)
        "revert: #{@commit.subject}\n\nThis reverts commit #{@commit.sha}.\n\n#{jobs}"
      end
    end
  end
end
