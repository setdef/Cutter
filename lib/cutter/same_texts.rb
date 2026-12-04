# frozen_string_literal: true

module Cutter
  class SameTexts
    def initialize(earlier, later)
      # Each later entry takes the first earlier entry of its text that no
      # entry before it took.
      @earlier = earlier.each_index.to_a
      waiting = @earlier.group_by { earlier.fetch(it).text }
      @pairs = later.each_with_index.to_h { |entry, at| [at, waiting[entry.text]&.shift] }.compact
      @later = later.each_index.to_a
    end

    def taken = @pairs.keys

    def gone = @earlier - @pairs.values

    def added = @later - taken
  end
end
