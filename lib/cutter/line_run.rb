# frozen_string_literal: true

require_relative "line_outcome"
require_relative "red_run"

module Cutter
  class LineRun
    def initialize(carrier, own)
      @carrier = carrier
      @own = own
    end

    def outcome(line, released)
      return LineUnsettled.new(line, "#{line} moved past #{line.short}, so the run on its tip carries fixes.") unless
        @carrier.github.branch(line.branch).commit == line.tip
      return RedRun.new(line) if others.any?(&:failed?)

      @carrier.onto(line, released, others.all?(&:passed?) ? :passed : :running)
    end

    private

    def others = @carrier.github.jobs.reject { it.id == @own }
  end
end
