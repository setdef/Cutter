# frozen_string_literal: true

module Cutter
  class Unfinished
    def initialize(tagged, why)
      @tagged = tagged
      @why = why
    end

    def go_on(step) = finish(step, @tagged.outputs)

    private

    def finish(step, outputs)
      step.output(**outputs, published: false, record: true)
      step.summarize("GitHub has published #{@tagged.tag} of #{@tagged.commit}, and #{@why}.")
    end
  end
end
