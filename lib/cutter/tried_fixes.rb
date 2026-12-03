# frozen_string_literal: true

require_relative "line_outcome"
require_relative "series"

module Cutter
  class TriedFixes
    def initialize(line, problems)
      @line = line
      @problems = problems
    end

    def empty? = @problems.empty?

    def carried = @problems.keys.reject { @problems[it] }

    def pushed = carried.empty? ? LineNotice.new(@line, said.strip) : yield

    def said
      skips = @problems.filter_map { |fix, problem| "#{fix.sha[0, 7]}, since #{problem}" if problem }
      skips.empty? ? "" : "Cutter skipped on #{@line} #{Series.new(skips)}. "
    end

    def to_s = Series.new(carried.map { it.sha[0, 7].to_s }).to_s
  end
end
