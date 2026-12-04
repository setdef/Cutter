# frozen_string_literal: true

require_relative "line_outcome"

module Cutter
  class RetiredLine < LineOutcome
    def initialize(line)
      # Nothing Cutter carries onto a line the policy retired, so a person
      # has nothing to put right there.
      super(line, "#{line} takes no fix, since the backport policy keeps it living for neither kind.")
    end
  end
end
