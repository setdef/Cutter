# frozen_string_literal: true

module Cutter
  class ListedTexts
    def initialize(changes)
      @counts = changes.map(&:text).tally
    end

    def take?(item)
      return false unless item.item?

      text = item.text
      taken = @counts.fetch(text, 0).positive?
      @counts[text] -= 1 if taken
      taken
    end
  end
end
