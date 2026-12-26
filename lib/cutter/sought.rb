# frozen_string_literal: true

module Cutter
  class Sought
    def initialize(before, after, below = nil)
      @before = before
      @after = after
      @below = below
    end

    def to_s = "Cutter looks for a version #{start} and #{finish}#{section}"

    private

    def start = @before.empty? ? "at the start of a line" : "after #{@before.inspect}"

    def finish = @after.empty? ? "at the end of a line" : "before #{@after.inspect}"

    def section
      ", below a line that starts with #{@below.inspect}" if @below
    end
  end
end
