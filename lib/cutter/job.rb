# frozen_string_literal: true

module Cutter
  class Job
    # @dynamic id, name
    attr_reader :id, :name

    def initialize(id, name, conclusion)
      @id = id
      @name = name
      # GitHub gives a job no conclusion until it ends.
      @conclusion = conclusion.to_s
    end

    def passed? = @conclusion == "success"

    def failed? = !@conclusion.empty? && !passed?
  end
end
