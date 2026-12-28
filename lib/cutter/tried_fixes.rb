# frozen_string_literal: true

require_relative "had_already"
require_relative "left_out_line"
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

    def pushed = told(carried.empty? ? LineNotice.new(@line, said.strip) : yield)

    def said = skips(@problems.compact).then { it ? "#{it} " : "" }

    def to_s = Series.new(carried.map { it.sha[0, 7].to_s }).to_s

    private

    def told(outcome)
      lacked = skips(@problems.compact.reject { |_, problem| problem.is_a?(HadAlready) })
      lacked ? LeftOutLine.new(@line, lacked, outcome) : outcome
    end

    def skips(problems)
      skipped = problems.map { |fix, problem| "#{fix.sha[0, 7]}, since #{problem}" }
      "Cutter skipped on #{@line} #{Series.new(skipped)}." unless skipped.empty?
    end
  end
end
