# frozen_string_literal: true

require_relative "parse_check"
require_relative "smell"

class RubyCriticReport
  class AnalysedFile
    def initialize(entry)
      @path = entry.fetch("path")
      @rating = entry.fetch("rating")
      @smells = entry.fetch("smells").map { |smell| Smell.new(@path, smell) }
      @parse_check = ParseCheck.new(@path)
    end

    def problems = rating_problems + @smells.map(&:to_s) + @parse_check.problems

    private

    def rating_problems
      @rating == "A" ? [] : ["#{@path} rates #{@rating}; every file must rate A"]
    end
  end
end
