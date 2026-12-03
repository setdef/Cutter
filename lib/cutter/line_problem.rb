# frozen_string_literal: true

require_relative "line_concerns"
require_relative "line_outcome"

module Cutter
  class LineProblem < LineWarning
    def initialize(line, summary, kind)
      super(line, summary, LineConcerns.public_send(kind, line, summary))
    end
  end
end
