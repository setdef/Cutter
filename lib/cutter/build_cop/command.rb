# frozen_string_literal: true

require "English"
require_relative "concerns"
require_relative "halt"
require_relative "inputs"
require_relative "outcome"
require_relative "refused"
require_relative "setup_stops"
require_relative "../git"
require_relative "../github/error"
require_relative "../step"
require_relative "../unusable_settings"

module Cutter
  module BuildCop
    class Command
      AGAIN = "the build cop's next run decides again from GitHub's answers"

      def initialize(env, out, now, tracker)
        @inputs = Inputs.new(env, now)
        @step = Step.new(env, out)
        @desk = @inputs.desk(tracker, @step)
        @halt = Halt.new(@step, SetupStops.new(@desk, Concerns, Concerns::SETUP))
      end

      def run(github, clones, app)
        @halt.starting(github.problem, app.problem) { failing { unsettled(github) || act(github, clones, app) } }
      end

      private

      def failing
        yield
      rescue OldGit
        # Running it again gives the same answer.
        @halt.stopped($ERROR_INFO.to_s)
      rescue GitHub::Rejected, FetchDenied
        # GitHub answers the caller's setup the same way in every run, and
        # only a person changes it, whether it refuses an API request or the
        # token's fetch of the repository.
        @halt.refused("#{$ERROR_INFO}; #{Refused::SAME}")
      rescue GitHub::Error, GitFailure
        # What GitHub or git answered this time, they may answer otherwise
        # in the next run, which decides again.
        @halt.later("#{$ERROR_INFO}; #{AGAIN}")
      end

      def unsettled(github)
        # With a settings file at the commit, its settings replace the
        # inputs, and a file Cutter can't use stops the run as an input it
        # can't read does.
        read = @inputs.reading(github)
        return @halt.stopped(read.problem) if read.is_a?(UnusableSettings)

        @inputs = read
        nil
      end

      def act(github, clones, app)
        branches = @inputs.branches(github)
        return @halt.quiet(@inputs.quiet) if branches.empty?

        decisions = branches.flat_map { it.decisions(github, clones) }
        Outcome.new(decisions, @inputs.hands(github, app), revert: @inputs.revert?).take(@step, @desk)
      end
    end
  end
end
