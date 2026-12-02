# frozen_string_literal: true

module Cutter
  class Series
    def initialize(items, conjunction = "and")
      @items = items
      @conjunction = conjunction
    end

    def to_s
      return @items.join(" #{@conjunction} ") if @items.size < 3

      *others, last = @items
      "#{others.join(', ')}, #{@conjunction} #{last}"
    end
  end
end
