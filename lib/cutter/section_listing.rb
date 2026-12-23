# frozen_string_literal: true

require_relative "same_texts"

module Cutter
  class SectionListing
    def self.of(section) = section.changes.then { new(it.to_a) unless it.empty? }

    def initialize(listed)
      @listed = listed
    end

    def of(_section) = @listed

    def added(section) = SameTexts.new(@listed, section).added.map { section.fetch(it) }
  end
end
