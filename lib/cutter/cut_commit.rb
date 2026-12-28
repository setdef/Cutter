# frozen_string_literal: true

module Cutter
  class CutCommit
    # @dynamic problem
    attr_reader :problem

    def initialize(written, problem = nil)
      @written = written
      @problem = problem
    end

    def writes?(tag) = @written.include?(tag.to_s)
  end
end
