# frozen_string_literal: true

module Cutter
  class Job
    # The conclusion of a job that did its work.
    PASSED = %w[success].freeze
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

    def ended?(conclusions) = conclusions.include?(@conclusion)

    def passed? = ended?(PASSED)

    def green? = ended?(GREEN)

    def failed? = !@conclusion.empty? && !green?
  end
end
