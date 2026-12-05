# frozen_string_literal: true

module Cutter
  class UnusableSettings
    def initialize(problem, path = nil)
      @problem = problem
      @path = path
    end

    # @dynamic problem, path
    attr_reader :problem, :path

    def within(lead) = UnusableSettings.new("#{lead}#{@problem}", @path)
  end
end
