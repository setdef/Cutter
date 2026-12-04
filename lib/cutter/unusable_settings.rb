# frozen_string_literal: true

module Cutter
  class UnusableSettings
    def initialize(problem)
      @problem = problem
    end

    # @dynamic problem
    attr_reader :problem
  end
end
