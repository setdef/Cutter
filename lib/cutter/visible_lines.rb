# frozen_string_literal: true

require_relative "hidden_lines"

module Cutter
  class VisibleLines
    include Enumerable

    def initialize(lines)
      @lines = lines
    end

    def each(&) = indices.each { yield @lines.fetch(it) }

    def indices
      hidden = HiddenLines.new
      @lines.each_index.reject { hidden.hide?(@lines.fetch(it)) }
    end
  end
end
