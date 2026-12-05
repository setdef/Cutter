# frozen_string_literal: true

module Cutter
  class UnusableSettings
    def initialize(problem, path = nil, line = nil, column = nil)
      @problem = problem
      @path = path
      @line = line
      @column = column
    end

    # @dynamic problem, path, line, column
    attr_reader :problem, :path, :line, :column

    def within(lead) = UnusableSettings.new("#{lead}#{@problem}", @path, @line, @column)
  end
end
