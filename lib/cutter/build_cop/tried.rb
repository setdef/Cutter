# frozen_string_literal: true

require_relative "red_jobs"
require_relative "reruns"
require_relative "report"
require_relative "rerun"
require_relative "runner_wait"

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
        # CI that can't start is red, whichever jobs the branch's run failed.
        return true unless red.started?
        return false unless @jobs.started?

        # A job that failed on the branch and again in a rerun on the trial
        # says the commit fails as the branch did.
        judged if @run.rerun?
      end

      def short = @trial.short

      def pending(failure, _suspects) = stalled(failure)

      private

      def stalled(failure)
        # The report of a stranded job says where the trial ran itself.
        placed = failure.before(@run.placed(@trial.place))
        # A rerun that ended gets here only for want of a runner, and a trial
        # reports that in its own words, not the branch's.
        step = Reruns.new(placed).decision unless @run.rerun?
        step || retried(placed) || Report.new(failure.before(@run), unplaced)
      end

      def retried(failure)
        # A job that never got a runner gets the reruns it gets on the branch.
        Rerun.new(failure) unless failure.runner_wait.over?(@run)
      end

      def judged
        return true if @jobs.shares?(red)

        # A job that never got a runner says nothing of the commit.
        false if stranded.none?
      end

      def red = @red ||= RedJobs.of(@run.red_jobs(@github))

      def stranded = red.stranded(@jobs.ran)

      def unplaced
        "Its job #{stranded} never got a runner #{@trial.place}, so the build cop can't tell whether that commit " \
          "fails it, and reverts nothing. It runs such a job again only #{RunnerWait::LIMITS}."
      end
    end
  end
end
