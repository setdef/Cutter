# frozen_string_literal: true

require "English"
require_relative "calling_workflow"
require_relative "concerns"
require_relative "../issues"
require_relative "inputs"
require_relative "refused"
require_relative "watched"
require_relative "verbatim"
require_relative "watch"
require_relative "../github/error"
require_relative "../step"

module Cutter
  module BuildCop
    class Watcher
      NONE = "No CI run that the run's token started is queued or in progress, so the build cop watches none."

      def initialize(env, out, now, tracker)
        @watched = Watched.new(Inputs.new(env, now), now)
        @calling = CallingWorkflow.new(env)
        @step = Step.new(env, out)
        # The job watches only with `revert: true`.
        @desk = Issues.desk(env, tracker, @step)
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
        problem = github.problem ? "the build cop's watch got no GitHub token on standard input" : @watched.problem
        problem ? stop(problem) : watch(github, Watch.new(@watched.runs(github), timer))
      end

      def watch(github, watch)
        return note(NONE) if watch.none?

        ended = watch.ended(github)
        @calling.start(github)
        # GitHub started the build cop, which it refuses a watch whose setup
        # lacks something.
        @desk.settle([], [Concerns::WATCH],
                     note(ended ? "The #{ended} ended, so the build cop started #{@calling} again." : late))
      end

      def refused(message) = @desk.settle([Concerns.watch(message)], [], stop(message))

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
