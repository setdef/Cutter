# frozen_string_literal: true

require_relative "unpushed_line"

module Cutter
  class LinePush
    def initialize(line, clone, carrier)
      @line = line
      @clone = clone
      @carrier = carrier
    end

    private

    # @dynamic line, clone, carrier
    attr_reader :line, :clone, :carrier

    def settled(tried, problem)
      said = tried.said
      return UnpushedLine.new(line, said, problem).outcome if problem

      yield "#{said}#{line.carried(tried, clone.tip[0, 7].to_s)}"
    end
  end
end
