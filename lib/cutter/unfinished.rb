# frozen_string_literal: true

module Cutter
  class Unfinished
    def initialize(tagged, why)
      @tagged = tagged
      @why = why
    end

    def go_on(step) = step.summarize(finish(step, @tagged.outputs))

    def report(step)
      # A run for a branch keeps the outputs that name what its commit would
      # release as, and hands the release to the record step in two others.
      step.summarize(finish(step, @tagged.handed))
    end

    def tag = @tagged.tag

    def commit = @tagged.commit

    def said = "GitHub has published #{tag} of #{@tagged.commit}, and #{@why}."

    private

    def finish(step, outputs)
      step.output(**outputs, published: false, record: true)
      said
    end
  end
end
