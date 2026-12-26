# frozen_string_literal: true

module Cutter
  module BuildCop
    class RevertMessage
      def initialize(blame, failure)
        @blame = blame
        @failure = failure
      end

      def to_s
        jobs = @failure.red_jobs.listed(@failure.run.url)
        commit = @blame.commit
        "revert: #{commit.subject}\n\nThis reverts commit #{commit.sha}.\n\n#{@blame.note}#{jobs}"
      end
    end
  end
end
