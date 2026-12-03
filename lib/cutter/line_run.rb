# frozen_string_literal: true

require_relative "line_outcome"

module Cutter
  class LineRun
    def initialize(carrier, own)
      @carrier = carrier
      @own = own
    end

    def outcome(line, released)
      return @carrier.onto(line, released, verdict) if @carrier.github.branch(line.branch).commit == line.tip

      LineUnsettled.new(line, "#{line} moved past #{line.short}, so the run on its tip carries fixes.")
    end

    private

    def verdict
      # This run is the line's run on its tip: once every other job of it
      # passed, the tip passed, and otherwise the run's end tells.
      @carrier.github.jobs.all? { it.id == @own || it.passed? } ? :passed : :running
    end
  end
end
