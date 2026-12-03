# frozen_string_literal: true

module Cutter
  class Unfinished
    def initialize(tagged, why)
      @tagged = tagged
      @why = why
    end

    def go_on(step) = finish(step, @tagged.outputs)

    def report(step)
      # A run for a branch keeps the outputs that name what its commit would
      # release as, and hands the release to the record step in two others.
      finish(step, { "record-tag": @tagged.tag, "record-commit": @tagged.commit })
    end

    private

    def finish(step, outputs)
      step.output(**outputs, published: false, record: true)
      step.summarize("GitHub has published #{@tagged.tag} of #{@tagged.commit}, and #{@why}.")
    end
  end
end
