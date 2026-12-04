# frozen_string_literal: true

require "English"
require_relative "calling_workflow"
require_relative "watch_concerns"
require_relative "../issues"
require_relative "inputs"
require_relative "refused"
require_relative "stops"
require_relative "watched"
require_relative "verbatim"
require_relative "watch"
require_relative "../github/error"
require_relative "../step"
require_relative "../unusable_settings"

module Cutter
  module BuildCop
    class Watcher
      NONE = "No CI run that the run's token started is queued or in progress, so the build cop watches none."

      def initialize(env, out, now, tracker)
        @watched = Watched.new(Inputs.new(env, now), now)
        @calling = CallingWorkflow.new(env)
        @step = Step.new(env, out)
        # The job watches only with `revert: true`.
        @stops = Stops.new(Issues.desk(env, tracker, @step), WatchConcerns, WatchConcerns::KEY)
      end

      def run(github, timer)
        attempt(github, timer)
      rescue GitHub::Rejected
        # GitHub answers the caller's setup the same way in every run, and
        # only a person changes it, as for a workflow with no
        # `workflow_dispatch` trigger.
        refused("#{$ERROR_INFO}; #{Refused::SAME}")
      rescue GitHub::Error
        # The build cop's next run, started by `workflow_run` or its schedule,
        # decides again, so a failed run would only hand a person its work.
        later("#{$ERROR_INFO}; the build cop's schedule runs it again")
      end

      private

      def attempt(github, timer)
        # With no token, no issue can be filed either.
        return stop("the build cop's watch got no GitHub token on standard input") if github.problem

        # The settings file at the commit replaces the inputs here as in the
        # build cop job, which reads the same commit.
        watched = @watched.reading(github)
        return stopped(watched.problem) if watched.is_a?(UnusableSettings)

        watch(github, Watch.new(watched.runs(github), timer))
      end

      def watch(github, watch)
        # With no run to watch, the watch started nothing, so it learned
        # nothing about the start GitHub refused, which its issue reports.
        return note(NONE) if watch.none?

        ended = watch.ended(github)
        @calling.start(github)
        @stops.passed(note(ended ? "The #{ended} ended, so the build cop started #{@calling} again." : late))
      end

      def refused(message) = @stops.refused(message, stop(message))

      def stopped(message)
        # The build cop job reads the same input first, and files the one
        # issue for it, so a person hears of it there.
        @stops.elsewhere(stop(message))
      end

      def late
        "No run that the build cop watched ended within #{Watch::LIMIT / 60} minutes, so the build cop started " \
          "#{@calling} again, to watch on."
      end

      def note(text)
        @step.summarize(text)
        0
      end

      def stop(message)
        @step.error(message)
        @step.summarize(Verbatim.new(message).to_s)
        1
      end

      def later(message)
        @step.warning(message)
        note(Verbatim.new(message).to_s)
      end
    end
  end
end
