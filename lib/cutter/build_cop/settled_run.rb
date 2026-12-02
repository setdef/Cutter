# frozen_string_literal: true

module Cutter
  module BuildCop
    class SettledRun
      def initialize(run, attempt, label)
        @run = run
        @attempt = attempt
        @label = label
      end

      def id = @run.id

      def commit = @run.commit

      def url = @run.url

      def rerun? = @attempt.again?

      def attempts = @run.attempts

      def waiting? = @run.waiting?

      def ended? = @run.ended?

      def passed? = @attempt.passed?

      def failed? = @attempt.failed?

      def counted? = @attempt.counted?

      def red_jobs(github) = github.red_jobs(@run.id, @attempt.number)

      def to_s = @run.named(@label)
    end
  end
end
