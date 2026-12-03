# frozen_string_literal: true

require_relative "line_problem"

module Cutter
  class FailedCut < LineProblem
    def initialize(line, problem) = super(line, "#{problem}; Cutter cut no #{line}.", :uncut)
  end
end
