# frozen_string_literal: true

require_relative "checked_list"

module Cutter
  class ListRule
    def initialize(item)
      @item = item
    end

    def call(value, path)
      return path.problem("is not a list") unless value.is_a?(Array)

      CheckedList.new(value, path, @item).problem
    end
  end
end
