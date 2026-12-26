# frozen_string_literal: true

require_relative "attempts"
require_relative "run_page"
require_relative "settled_run"

module Cutter
  module BuildCop
    class CIRun
      # What the summary calls a run of the CI workflow.
      LABEL = "CI run"

      # @dynamic commit, created
      attr_reader :commit, :created

      def initialize(id:, commit:, attempt:, url:, created:)
        @page = RunPage.new(id, url)
        @commit = commit
        @attempt = attempt
        @created = created
      end

      def id = @page.id

      def url = @page.url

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
        SettledRun.new(self, Attempts.new(id, @attempt, github).newest(&:counted?), label)
      end

      def failing(github) = SettledRun.new(self, Attempts.new(id, @attempt, github).newest(&:failed?), LABEL)

      def latest(label) = SettledRun.new(self, @attempt, label)

      def red? = failed? || @attempt.again?

      def named(label) = @page.link(label)

      def to_s = named(LABEL)
    end
  end
end
