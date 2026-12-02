# frozen_string_literal: true

require_relative "clear"
require_relative "decision"

module Cutter
  module BuildCop
    class Bisect < Decision
      def self.next(failure, commits, trial)
        run = trial.running
        return new(failure, commits, trial) unless run

        Clear.new(failure.branch, "#{failure.run} failed, and the build cop bisects the #{commits.size} commits it " \
                                  "tested: it waits for #{run}, on `#{trial.branch}`, which tests #{trial.short}.")
      end

      def initialize(failure, commits, trial)
        super(failure)
        @commits = commits
        @trial = trial
      end

      def action = "bisect"

      def summary
        shorts = @commits.map(&:short)
        tried = @trial.short
        said("It tested #{shorts.size} commits since the last passing run, from #{shorts.first} to #{shorts.last}, " \
             "and one of them broke #{failure.shown_branch}. To find it, the build cop pushes `#{@trial.branch}` and " \
             "starts CI there, to judge #{tried} by the jobs that failed: #{failure.red_jobs}.")
      end

      def take(hands) = hands.bisect(@trial)
    end
  end
end
