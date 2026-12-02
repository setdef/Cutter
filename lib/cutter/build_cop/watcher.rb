# frozen_string_literal: true

require "English"
require_relative "calling_workflow"
require_relative "inputs"
require_relative "verbatim"
require_relative "watch"
require_relative "../github/error"
require_relative "../step"

module Cutter
  module BuildCop
    class Watcher
      NONE = "No CI run that the run's token started is queued or in progress, so the build cop watches none."

      def initialize(env, out, now, timer)
        @inputs = Inputs.new(env, now)
        @calling = CallingWorkflow.new(env)
        @step = Step.new(env, out)
        @timer = timer
      end

      def run(github)
        problem = github.problem ? "the build cop's watch got no GitHub token on standard input" : @inputs.problem
        problem ? stop(problem) : watch(github, @inputs.workflows.started(github, @inputs.since, @inputs.guarded))
      rescue GitHub::Error
        stop("#{$ERROR_INFO}; the build cop's schedule runs it again")
      end

      private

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
    end
  end
end
