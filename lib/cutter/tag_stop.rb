# frozen_string_literal: true

require_relative "release_concerns"

module Cutter
  class TagStop
    def initialize(tag, step, desk)
      @tag = tag
      @step = step
      @desk = desk
    end

    def refused(problem)
      # Settings Cutter can't use stop every run, as a packages input it
      # can't read does, and the error says why on each.
      @step.stop(problem)
      1
    end

    def held(problem)
      @step.stop(problem)
      @desk.settle([ReleaseConcerns.release(@tag, problem)], [], 1)
    end

    def waiting(error)
      # No later run finishes the release of a tag that a run for it left, so
      # a person hears of it whatever GitHub's error was.
      message = "#{error}; run the release job again"
      @step.stop(message)
      @desk.settle([ReleaseConcerns.waiting(@tag, message)], [], 1)
    end
  end
end
