# frozen_string_literal: true

require "English"
require_relative "calling_workflow"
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

      def initialize(env, out, now, timer)
        @watched = Watched.new(Inputs.new(env, now), now)
        @calling = CallingWorkflow.new(env)
        @step = Step.new(env, out)
        @timer = timer
      end

      def run(github)
        attempt(github)
      rescue GitHub::Rejected
        # GitHub answers the caller's setup the same way in every run, and
        # only a person changes it, as for a workflow with no
        # `workflow_dispatch` trigger.
        stop("#{$ERROR_INFO}; #{Refused::SAME}")
      rescue GitHub::Error
        # The build cop's next run, started by `workflow_run` or its schedule,
        # decides again, so a failed run would only hand a person its work.
        later("#{$ERROR_INFO}; the build cop's schedule runs it again")
      end

      private

      def attempt(github)
        problem = github.problem ? "the build cop's watch got no GitHub token on standard input" : @watched.problem
        problem ? stop(problem) : watch(github, @watched.runs(github))
      end

      def watch(github, runs)
        return note(NONE) if runs.empty?

        ended = Watch.new(runs, @timer).ended(github)
        @calling.start(github)
        note(ended ? "The #{ended} ended, so the build cop started #{@calling} again." : late)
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
