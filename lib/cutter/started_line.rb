# frozen_string_literal: true

module Cutter
  class StartedLine
    def initialize(outcome, starts)
      @outcome = outcome
      @starts = starts
    end

    def write(step)
      @outcome.write(step)
      @starts.each { it.tell(step) }
    end

    def concerns = [@outcome, *@starts].flat_map(&:concerns)

    def cleared = [@outcome, *@starts].flat_map(&:cleared)
  end
end
