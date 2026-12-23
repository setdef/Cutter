# frozen_string_literal: true

require_relative "changes"
require_relative "no_trail"
require_relative "rewording_doubt"
require_relative "same_texts"

module Cutter
  class EntriesSince
    def self.nothing(later) = new(later, NoTrail.new)

    def initialize(later, trail)
      @later = later.to_a
      @trail = trail
      @unchanged = SameTexts.new(trail.listed, @later)
      @places = nil
    end

    def fresh = Changes.new(entries(@later.each_index.to_a - places))

    def released = Changes.new(entries(places))

    def doubt(tag, changelog) = RewordingDoubt.new(entries(places - @unchanged.taken), tag, changelog)

    private

    def entries(places) = places.map { @later.fetch(it) }

    def places = @places ||= match.taken.sort

    def match
      # Only a released entry whose text is gone can have been reworded, and
      # only into an entry of another text, so otherwise no commit is read.
      @unchanged.replaced? ? SameTexts.new(@trail.followed, @later) : @unchanged
    end
  end
end
