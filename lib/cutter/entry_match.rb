# frozen_string_literal: true

module Cutter
  class EntryMatch
    def initialize(earlier, later)
      @earlier = earlier
      @later = later
    end

    def fresh = @later.since(@earlier)

    def reworded = []
  end
end
