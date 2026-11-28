# frozen_string_literal: true

require_relative "smell"

class RubyCriticReport
  class AnalysedFile
    def initialize(entry)
      @path = entry.fetch("path")
      @rating = entry.fetch("rating")
      @smells = entry.fetch("smells").map { |smell| Smell.new(@path, smell) }
    end

    def problems = rating_problems + @smells.map(&:to_s)

    private

    def rating_problems
      @rating == "A" ? [] : ["#{@path} rates #{@rating}; every file must rate A"]
    end
  end
end
