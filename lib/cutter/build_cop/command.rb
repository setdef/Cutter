# frozen_string_literal: true

require "English"
require_relative "inputs"
require_relative "outcome"
require_relative "../git"
require_relative "../github/error"
require_relative "../step"
require_relative "verbatim"

module Cutter
  module BuildCop
    class Command
      NOTHING = { action: "none", commit: "", run: "" }.freeze

      def initialize(env, out, now)
        @inputs = Inputs.new(env, now)
        @step = Step.new(env, out)
      end

      def run(github, clones, app)
        problem = github.problem || @inputs.problem
        problem ? stop(problem) : act(github, clones, app)
      rescue OldGit
        # Running it again gives the same answer.
        stop($ERROR_INFO.to_s)
      rescue GitHub::Error, GitFailure
        stop("#{$ERROR_INFO}; run the build cop again")
      end

      private

      def act(github, clones, app)
        branches = @inputs.branches(github)
        return quiet if branches.empty?

        decisions = branches.flat_map { it.decisions(github, clones) }
        Outcome.new(decisions, @inputs.hands(github, app), revert: @inputs.revert?).take(@step)
      end

      def quiet
        @step.output(NOTHING)
        @step.summarize(@inputs.quiet)
        0
      end

      def stop(message)
        @step.error(message)
        @step.output(NOTHING)
        @step.summarize(Verbatim.new(message).to_s)
        1
      end
    end
  end
end
