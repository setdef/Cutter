# frozen_string_literal: true

module Cutter
  module BuildCop
    class RevertMessage
      def self.blaming(blame, failure)
        new(blame.commit, "#{blame.note}#{failure.red_jobs.listed(failure.run.url)}")
      end

      def initialize(commit, note)
        @commit = commit
        @note = note
      end

      def to_s = "revert: #{@commit.subject}\n\nThis reverts commit #{@commit.sha}.\n\n#{@note}".strip.concat("\n")
    end
  end
end
