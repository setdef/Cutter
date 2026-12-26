# frozen_string_literal: true

require_relative "last_passes"

module Cutter
  module BuildCop
    class EarlierRuns
      def initialize(guarded, red, github)
        @guarded = guarded
        @red = red
        @github = github
      end

      def last_passes(jobs, pass)
        settled = from(pass).lazy.map { @guarded.settle(it, @github) }
        LastPasses.new(settled.select { it.attempt.counted? }, @github, jobs)
      end

      private

      def from(pass)
        # The last run that passed comes first: most often every job that failed
        # passed in it, and then no other run is looked at.
        @guarded.runs.older(@red).partition { it.id == pass&.id }.flatten
      end
    end
  end
end
