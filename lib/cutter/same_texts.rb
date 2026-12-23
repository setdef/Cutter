# frozen_string_literal: true

require_relative "waiting_entries"

module Cutter
  class SameTexts
    def initialize(earlier, later)
      # Each later entry takes the first earlier entry of its text, and of at
      # least its change, that no entry before it took, so that an entry moved
      # under a heading of more change is no released one.
      @earlier = earlier.each_index.to_a
      waiting = WaitingEntries.new(earlier)
      @pairs = later.each_with_index.to_h { |entry, at| [at, waiting.take(entry)] }.compact
      @later = later.each_index.to_a
    end

    def taken = @pairs.keys

    def gone = @earlier - @pairs.values

    def added = @later - taken

    def replaced? = gone.any? && added.any?
  end
end
