# frozen_string_literal: true

require_relative "job_list"

module Cutter
  module BuildCop
    class Untried
      # @dynamic run, failed
      attr_reader :run, :failed

      def initialize(trial, github)
        @trial = trial
        @github = github
        @run = trial.running
        @failed = JobList.new([])
      end

      def verdict = :untold

      def passes = @run&.jobs(@github)&.passed.to_a

      def unpassed(retrial) = pending(retrial.steps)

      def pending(steps)
        run = @run
        run ? steps.wait(run, @trial) : steps.start(@trial)
      end
    end
  end
end
