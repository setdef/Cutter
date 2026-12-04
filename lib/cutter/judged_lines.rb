# frozen_string_literal: true

require_relative "retired_line"

module Cutter
  class JudgedLines
    # @dynamic living
    attr_reader :living

    def initialize(living)
      @living = living
    end

    def kinds_of(branch) = @living.find { |line, _| line.branch == branch }&.last

    def gone(branches) = branches.reject { living?(it) }.map { RetiredLine.new(it) }

    private

    def living?(line) = @living.any? { |kept, _| kept.branch == line.branch }
  end
end
