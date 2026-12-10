# frozen_string_literal: true

require_relative "trigger"

module Cutter
  class SeenRun
    def initialize(id:, event:, status:, url:)
      @id = id
      @event = event
      @status = status
      @url = url
    end

    # @dynamic id
    attr_reader :id

    def of_commit?
      # A run of a pull request lists the pull request's head commit, and
      # tests a merge of it into the base branch, so it says nothing of the
      # commit it lists. Only the events Cutter runs for count.
      Trigger::EVENTS.include?(@event)
    end

    def going? = @status != "completed"

    def to_s = "run [#{@id}](#{@url})"
  end
end
