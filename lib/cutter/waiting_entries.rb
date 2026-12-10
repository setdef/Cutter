# frozen_string_literal: true

module Cutter
  class WaitingEntries
    def initialize(entries)
      @waiting = entries.each_with_index.to_a
    end

    def take(entry) = @waiting.delete(@waiting.find { |waiting, _| waiting.kept_as?(entry) })&.last
  end
end
