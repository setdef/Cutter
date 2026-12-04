# frozen_string_literal: true

module Cutter
  class CheckedList
    def initialize(items, path, rule)
      @items = items
      @path = path
      @rule = rule
    end

    def problem = @items.each_with_index.lazy.filter_map { |item, at| @rule.call(item, @path.index(at)) }.first
  end
end
