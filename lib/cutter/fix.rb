# frozen_string_literal: true

module Cutter
  class Fix
    def initialize(sha, changes)
      @sha = sha
      @changes = changes
    end

    # @dynamic sha, changes
    attr_reader :sha, :changes
  end
end
