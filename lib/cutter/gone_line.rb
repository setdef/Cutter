# frozen_string_literal: true

require_relative "line_outcome"

module Cutter
  class GoneLine < LineOutcome
    def initialize(line)
      # No line of the project to say anything of, and nothing for a person
      # to put right, so the run only closes the line's issue.
      super(line, "")
    end

    def write(_step) = nil
  end
end
