# frozen_string_literal: true

require_relative "cut_short"
require_relative "unplaced"

module Cutter
  module BuildCop
    class Stalled
      RESULT = "so the build cop can't tell whether that commit fails it, and reverts nothing."

      def self.in(jobs, wait)
        [Unplaced.new(jobs.stranded, wait), CutShort.new(jobs.canceled)].find(&:any?)&.then { new(it) }
      end

      def initialize(stall)
        @stall = stall
      end

      def over?(run) = @stall.over?(run)

      def at(place) = "#{@stall} #{place}, #{RESULT} It runs such a job again only #{@stall.limits}."
    end
  end
end
