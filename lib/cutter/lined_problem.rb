# frozen_string_literal: true

module Cutter
  class LinedProblem
    def initialize(message, line = nil)
      @message = message
      @line = line
    end

    # @dynamic message, line
    attr_reader :message, :line
  end
end
