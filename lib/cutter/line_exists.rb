# frozen_string_literal: true

require_relative "line_outcome"

module Cutter
  class LineExists < LineUnsettled
    def initialize(line)
      # A look at a branch that a person cut says nothing of how it stands.
      super(line, "#{line} exists already, so Cutter cut no branch.")
    end
  end
end
