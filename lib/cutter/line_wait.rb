# frozen_string_literal: true

require_relative "line_outcome"
require_relative "line_start"

module Cutter
  class LineWait
    def initialize(line, _released, _carrier)
      @line = line
    end

    def outcome
      # The run's own release job carries fixes onto the line once it passes.
      LineUnsettled.new(@line, "#{@line} waits for its CI run on #{@line.short} to end.")
    end
  end

  class UntestedLine
    def initialize(line, _released, carrier)
      @line = line
      @carrier = carrier
    end

    def outcome
      # A line whose tip no run tests would wait forever, so Cutter starts one.
      LineStart.new(@line, @carrier).outcome("#{@line} has no CI run on its tip, #{@line.short}", LineUnsettled)
    end
  end
end
