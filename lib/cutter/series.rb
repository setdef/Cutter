# frozen_string_literal: true

module Cutter
  class Series
    def initialize(items)
      @items = items
    end

    def to_s
      return @items.join(" and ") if @items.size < 3

      *others, last = @items
      "#{others.join(', ')}, and #{last}"
    end
  end
end
