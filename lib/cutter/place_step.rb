# frozen_string_literal: true

module Cutter
  class PlaceStep
    def initialize(texts, change, sought)
      @texts = texts
      @change = change
      @sought = sought
      @now = texts.call(change.sha)
    end

    def by_cutter
      # Cutter moves no place, so the two texts have the same places in turn.
      parent = @change.parent
      raised = @now.zip(@texts.call(parent)).filter_map { |now, was| was if @sought.include?(now) }
      [parent, raised.uniq, []]
    end

    def by_person
      # A merge took the text from whichever parent had it.
      parents = @change.parents
      parent = parents.find { added(it).empty? } || parents.first.to_s
      wrote = added(parent)
      [parent, @sought - wrote, wrote]
    end

    private

    def added(parent)
      # A place that only moved, or whose line was reworded, leaves as many
      # places with the version as before.
      was = @texts.call(parent)
      @sought.select { @now.count(it) > was.count(it) }
    end
  end
end
