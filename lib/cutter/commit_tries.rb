# frozen_string_literal: true

require_relative "push_answer"

module Cutter
  class CommitTries
    TRIES = 3

    def initialize(commit)
      @commit = commit
      @last = nil
    end

    # @dynamic last
    attr_reader :last

    def result
      @last = TRIES.times.lazy.map { @commit.result }.find { !PushAnswer::RACED.equal?(it) } || PushAnswer::RACED
    end
  end
end
