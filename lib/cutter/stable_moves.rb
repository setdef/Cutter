# frozen_string_literal: true

require_relative "stable_move"

module Cutter
  class StableMoves
    def initialize(github, report)
      @github = github
      @report = report
    end

    def after(released)
      released.map(&:stable).each { StableMove.new(it, @github, @report.of_stable(it.name)).run }
    end
  end
end
