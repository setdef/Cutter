# frozen_string_literal: true

require_relative "entry_trail"

module Cutter
  class DatedTrail < EntryTrail
    def initialize(section, edits, listed)
      super(section, edits)
      @listed = listed
    end

    # @dynamic listed
    attr_reader :listed
  end
end
