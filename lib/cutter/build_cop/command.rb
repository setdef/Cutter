# frozen_string_literal: true

require "English"
require_relative "concerns"
require_relative "inputs"
require_relative "outcome"
require_relative "refused"
require_relative "../git"
require_relative "../github/error"
require_relative "../step"
require_relative "verbatim"

module Cutter
  module BuildCop
    class Command
      NOTHING = { action: "none", commit: "", run: "" }.freeze
      AGAIN = "the build cop's next run decides again from GitHub's answers"

      def initialize(env, out, now, tracker)
        @inputs = Inputs.new(env, now)
        @step = Step.new(env, out)
        @desk = @inputs.desk(tracker, @step)
      end

      def run(github, clones, app)
        problem = github.problem || app.problem || @inputs.problem
        problem ? stop(problem) : failing { act(github, clones, app) }
      end

      private

      def failing
        yield
      rescue OldGit
        # Running it again gives the same answer.
        stop($ERROR_INFO.to_s)
      rescue GitHub::Rejected, FetchDenied
        # GitHub answers the caller's setup the same way in every run, and
        # only a person changes it, whether it refuses an API request or the
        # token's fetch of the repository.
        refused("#{$ERROR_INFO}; #{Refused::SAME}")
      rescue GitHub::Error, GitFailure
        # What GitHub or git answered this time, they may answer otherwise
        # in the next run, which decides again.
        later("#{$ERROR_INFO}; #{AGAIN}")
      end

      def act(github, clones, app)
        branches = @inputs.branches(github)
        return quiet if branches.empty?

        decisions = branches.flat_map { it.decisions(github, clones) }
        Outcome.new(decisions, @inputs.hands(github, app), revert: @inputs.revert?).take(@step, @desk)
      end

      def quiet
        @step.output(NOTHING)
        @step.summarize(@inputs.quiet)
        # The run got past the requests every run makes.
        @desk.settle([], [Concerns::SETUP], 0)
      end

      def refused(message) = @desk.settle([Concerns.setup(message)], [], stop(message))

      def stop(message)
        @step.error(message)
        report(message, 1)
      end

      def later(message)
        @step.warning(message)
        report(message, 0)
      end

      def report(message, status)
        @step.output(NOTHING)
        @step.summarize(Verbatim.new(message).to_s)
        status
      end
    end
  end
end
