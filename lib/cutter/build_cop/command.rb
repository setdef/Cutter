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

      def run(github, clones)
        problem = problem_of(github)
        problem ? stop(problem) : act(github, clones)
      rescue OldGit
        # Running it again gives the same answer.
        stop($ERROR_INFO.to_s)
      rescue GitHub::Error, GitFailure
        stop("#{$ERROR_INFO}; run the build cop again")
      end

      private

      def problem_of(github) = github.problem ? "the build cop got no GitHub token on standard input" : @inputs.problem

      def act(github, clones)
        branches = @inputs.branches(github)
        return quiet if branches.empty?

        decisions = branches.flat_map { it.decisions(github, clones) }
        Outcome.new(decisions, @inputs.hands(github), revert: @inputs.revert?).take(@step)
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
