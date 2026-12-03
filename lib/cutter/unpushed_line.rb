# frozen_string_literal: true

require_relative "line_outcome"

module Cutter
  class UnpushedLine
    def initialize(line, said, problem)
      @line = line
      @said = said
      @problem = problem
    end

    def outcome = LineWarning.new(@line, "#{@said}#{@problem}")
  end
end
