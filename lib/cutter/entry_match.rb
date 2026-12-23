# frozen_string_literal: true

require_relative "change_blocks"
require_relative "entry_lines"
require_relative "entry_ranks"
require_relative "replacement"
require_relative "rewordings"
require_relative "same_texts"

module Cutter
  class EntryMatch
    def initialize(earlier, later)
      @earlier = earlier.to_a
      @later = later.to_a
      @same = SameTexts.new(@earlier, @later)
      @rewordings = nil
    end

    def fresh
      counted = [*@same.taken, *rewordings.reworded]
      Changes.new(@later.reject.with_index { |_, at| counted.include?(at) })
    end

    def replacements
      rewordings.replacements.map { replacement(it) }
    end

    private

    def replacement(block)
      Replacement.new(block.gone.map { @earlier.fetch(it) }, block.added.map { @later.fetch(it) })
    end

    def rewordings = @rewordings ||= Rewordings.new(blocks, @same.added, EntryRanks.new(@earlier, @later))

    def blocks
      # Only a released entry that no later entry has the text of can have
      # been reworded, so with none gone no diff is needed.
      gone = @same.gone
      return [] if gone.empty?

      ChangeBlocks.new(EntryLines.new(@earlier), EntryLines.new(@later)).among(gone, @same.added)
    end
  end
end
