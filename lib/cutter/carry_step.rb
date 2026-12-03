# frozen_string_literal: true

require "English"
require_relative "github/error"

module Cutter
  class CarryStep
    def initialize(inputs, step, desk)
      @inputs = inputs
      @step = step
      @desk = desk
    end

    def run(github, clones)
      return quiet("the carry step got no GitHub token on standard input") if github.problem

      settle(@inputs.scope(github, clones).outcomes)
    rescue GitHub::Error
      # Every run for trunk that publishes, and every passing run of a line,
      # looks again.
      quiet("#{$ERROR_INFO}; a later run carries fixes onto the release lines")
    end

    private

    def quiet(message)
      @step.note(message, message)
      0
    end

    def settle(outcomes)
      outcomes.each { it.write(@step) }
      concerns = outcomes.filter_map(&:concern)
      # A line looked at with nothing for a person has no open issue.
      @desk.settle(concerns, outcomes.reject(&:concern).map(&:key), 0)
    end
  end
end
