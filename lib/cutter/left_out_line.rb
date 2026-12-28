# frozen_string_literal: true

require_relative "line_concerns"

module Cutter
  class LeftOutLine
    def initialize(line, lacked, outcome)
      @line = line
      @lacked = lacked
      @outcome = outcome
    end

    def write(step) = @outcome.write(step)

    def concerns
      told = @outcome.concerns
      # A line has one issue. The one for a push that a person has to act on
      # lists every skipped fix already.
      concern = LineConcerns.skipped(@line, @lacked)
      told.any? { it.marker.to_s == concern.marker.to_s } ? told : [*told, concern]
    end

    def cleared = @outcome.cleared - [LineConcerns.key(@line)]
  end
end
