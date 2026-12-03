# frozen_string_literal: true

require_relative "line_concerns"
require_relative "line_outcome"

module Cutter
  class FailedCut < LineWarning
    def initialize(line, problem)
      summary = "#{problem}; Cutter cut no #{line}."
      super(line, summary, LineConcerns.uncut(line, summary))
    end
  end
end
