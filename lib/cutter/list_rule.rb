# frozen_string_literal: true

require_relative "checked_list"

module Cutter
  class ListRule
    def initialize(item)
      @item = item
    end

    def call(value, path) = value.is_a?(Array) ? CheckedList.new(value, path, @item).problem : "#{path} is not a list"
  end
end
