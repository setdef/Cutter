# frozen_string_literal: true

require_relative "unfinished"

module Cutter
  class SoleRelease
    def initialize(step)
      @step = step
    end

    def published(tagged)
      @step.publish(tagged)
      # The record step takes a run for a branch's release from these.
      @step.output(tagged.handed)
    end

    def unfinished(tagged, why) = Unfinished.new(tagged, why).report(@step)
  end
end
