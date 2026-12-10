# frozen_string_literal: true

require_relative "change_rise"

module Cutter
  class EntryRanks
    def initialize(earlier, later)
      @earlier = earlier.map(&:rank)
      @later = later.map(&:rank)
    end

    def released(places) = places.map { @earlier.fetch(it) }

    def rise(released, added) = ChangeRise.new(released, added.map { [it, @later.fetch(it)] })
  end
end
