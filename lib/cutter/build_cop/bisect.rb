# frozen_string_literal: true

require_relative "decision"
require_relative "waiting"

module Cutter
  module BuildCop
    class Bisect < Decision
      def self.next(failure, commits, trial)
        run = trial.running
        return new(failure, commits, trial) unless run

        Waiting.new(failure.branch, "#{failure.run} #{failure.red_jobs.outcome}, and the build cop bisects the " \
                                    "#{commits.size} commits it tested: it waits for #{run}, #{trial.place}.")
      end

      def initialize(failure, commits, trial)
        super(failure)
        @commits = commits
        @trial = trial
      end

      def action = "bisect"

      def pending? = true

      def summary
        shorts = @commits.map(&:short)
        tried = @trial.short
        said("It tested #{shorts.size} commits since the last passing run, from #{shorts.first} to #{shorts.last}, " \
             "and one of them broke #{failure.shown_branch}. To find it, the build cop pushes #{@trial.shown} and " \
             "starts CI there, to judge #{tried} by #{failure.red_jobs.judging}.")
      end

      def take(hands) = hands.bisect(@trial)
    end
  end
end
