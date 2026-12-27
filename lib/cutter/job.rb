# frozen_string_literal: true

module Cutter
  class Job
    # The conclusions of a job that leave its run green.
    GREEN = %w[success skipped neutral].freeze

    # @dynamic id, name
    attr_reader :id, :name

    def initialize(id, name, conclusion)
      @id = id
      @name = name
      # GitHub gives a job no conclusion until it ends.
      @conclusion = conclusion.to_s
    end

    def passed? = @conclusion == "success"

    def green? = GREEN.include?(@conclusion)

    def failed? = !@conclusion.empty? && !passed?
  end
end
