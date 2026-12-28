# frozen_string_literal: true

module Cutter
  class HadAlready
    def initialize(branch)
      @branch = branch
    end

    def to_s = "#{@branch} has its change already"
  end
end
