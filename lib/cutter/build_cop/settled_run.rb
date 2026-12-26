# frozen_string_literal: true

module Cutter
  module BuildCop
    class SettledRun
      # @dynamic attempt
      attr_reader :attempt

      def initialize(run, attempt, label, place = "")
        @run = run
        @attempt = attempt
        @label = label
        @place = place
      end

      def placed(place) = SettledRun.new(@run, @attempt, @label, place)

      def stopped(job) = StoppedRun.new(job, @run, @attempt, @label, @place)

      def id = @run.id

      def commit = @run.commit

      def url = @run.url

      def attempts = @run.attempts

      def created = @run.created

      def waiting? = @run.waiting?

      def ended? = @run.ended?

      def passed? = @attempt.passed?

      def failed? = @attempt.failed?

      def jobs(github) = github.attempt_jobs(id, @attempt.number)

      def rerun(github) = github.rerun_failed_jobs(id)

      def to_s
        named = @run.named(@label)
        @place.empty? ? named : "#{named} (#{@place})"
      end
    end
  end
end

# StoppedRun is a SettledRun, which makes one, so only this file requires it.
require_relative "stopped_run"
