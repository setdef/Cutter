# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "unusable_settings"

module Cutter
  class CarryStep
    def initialize(inputs, step, desk)
      @inputs = inputs
      @step = step
      @desk = desk
    end

    def run(github, clones)
      return quiet("the carry step got no GitHub token on standard input") if github.problem

      carry(@inputs.settings(github), github, clones)
    rescue GitHub::Error
      # Every run for trunk that publishes, and every passing run of a line,
      # looks again.
      quiet("#{$ERROR_INFO}; a later run carries fixes onto the release lines")
    end

    private

    def carry(settings, github, clones)
      case settings
      when UnusableSettings then quiet(settings.problem)
      else settle(@inputs.scopes(settings, github, clones).flat_map(&:outcomes))
      end
    end

    def quiet(message)
      @step.note(message, message)
      0
    end

    def settle(outcomes)
      outcomes.each { it.write(@step) }
      # A line looked at and found well has no open issue.
      @desk.settle(outcomes.flat_map(&:concerns), outcomes.flat_map(&:cleared), 0)
    end
  end
end
