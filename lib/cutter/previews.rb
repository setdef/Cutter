# frozen_string_literal: true

require_relative "step"

module Cutter
  class Previews
    def self.of(previews) = previews.one? ? previews.fetch(0) : new(previews)

    def initialize(previews)
      @previews = previews
    end

    def report(step)
      lines = PreviewLines.new(step)
      @previews.each { it.report(lines) }
      step.output(Step::UNNAMED)
    end
  end

  class PreviewLines
    def initialize(step)
      @step = step
    end

    def preview(summary, problem: nil, **) = @step.note(summary, problem)

    def notice(message) = @step.notice(message)
  end
end
