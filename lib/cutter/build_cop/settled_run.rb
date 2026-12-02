# frozen_string_literal: true

module Cutter
  module BuildCop
    class SettledRun
      def initialize(run, attempt)
        @run = run
        @attempt = attempt
      end

      def id = @run.id

      def commit = @run.commit

      def url = @run.url

      def rerun? = @attempt.again?

      def attempts = @run.attempts

      def waiting? = @run.waiting?

      def passed? = @attempt.passed?

      def failed? = @attempt.failed?

      def counted? = @attempt.counted?

      def red_jobs(github) = github.red_jobs(@run.id, @attempt.number)

      def to_s = @run.to_s
    end
  end
end
