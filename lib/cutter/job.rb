# frozen_string_literal: true

module Cutter
  class Job
    # @dynamic id, name
    attr_reader :id, :name

    def initialize(id, name, conclusion)
      @id = id
      @name = name
      @conclusion = conclusion
    end

    def passed? = @conclusion == "success"
  end
end
