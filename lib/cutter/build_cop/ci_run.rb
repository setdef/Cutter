# frozen_string_literal: true

require_relative "settled_run"

module Cutter
  module BuildCop
    class CIRun
      # What the summary calls a run of the CI workflow.
      LABEL = "CI run"

      # @dynamic id, commit, url
      attr_reader :id, :commit, :url

      def initialize(id:, commit:, attempt:, url:)
        @id = id
        @commit = commit
        @attempt = attempt
        @url = url
      end

      def passed? = @attempt.passed?

      def failed? = @attempt.failed?

      def counted? = @attempt.counted?

      def attempts = @attempt.number

      def waiting? = @attempt.again? && !@attempt.ended?

      def ended? = @attempt.ended?

      def settled(github, label = LABEL)
        # A newer push can cancel a rerun that waits, so a run whose first
        # attempt failed can end canceled. The run is judged by its latest
        # attempt that ended as success, failure, or timed out, not by the
        # latest.
        attempt = @attempt
        attempt = github.attempt(@id, attempt.number - 1) until attempt.counted? || !attempt.again?
        SettledRun.new(self, attempt, label)
      end

      def named(label) = "#{label} [#{@id}](#{@url})"

      def to_s = named(LABEL)
    end
  end
end
