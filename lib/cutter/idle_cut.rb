# frozen_string_literal: true

module Cutter
  class IdleCut
    def initialize(notice)
      @notice = notice
    end

    def candidates(step)
      step.summarize(@notice)
      []
    end

    def commit(_candidates) = nil
  end
end
