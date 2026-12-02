# frozen_string_literal: true

require_relative "bisect"
require_relative "red_jobs"
require_relative "reruns"
require_relative "report"

module Cutter
  module BuildCop
    class Tried
      def initialize(trial, run, github, jobs)
        @trial = trial
        @run = run
        @github = github
        @jobs = jobs
      end

      def failing
        return false if @run.passed?

        # A job that failed on the branch and again in a rerun on the trial
        # says the commit fails as the branch did.
        judged if @run.rerun?
      end

      def short = @trial.short

      def pending(failure, suspects) = stalled(failure) || Bisect.next(failure, suspects, @trial)

      private

      def stalled(failure)
        tried = failure.before(@run)
        Reruns.new(tried).decision || Report.new(tried, unplaced)
      end

      def judged
        return true if @jobs.shares?(red)

        # A job that never got a runner says nothing of the commit.
        false if stranded.none?
      end

      def red = @red ||= RedJobs.new(@run.red_jobs(@github))

      def stranded = red.stranded(@jobs.ran)

      def unplaced
        "Its job #{stranded} never got a runner on `#{@trial.branch}`, which tests #{@trial.short}, so the build " \
          "cop can't tell whether that commit fails it, and reverts nothing."
      end
    end
  end
end
