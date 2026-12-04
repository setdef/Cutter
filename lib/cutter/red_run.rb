# frozen_string_literal: true

require_relative "line_outcome"

module Cutter
  class RedRun < LineUnsettled
    def initialize(line)
      # The line's own run failed, so it has nothing to wait for, and a red
      # line is the build cop's and the line's issue's concern.
      super(line, "#{line} carries nothing from its CI run on #{line.short}, whose other jobs didn't pass.")
    end
  end
end
