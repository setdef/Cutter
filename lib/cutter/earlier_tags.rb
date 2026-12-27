# frozen_string_literal: true

module Cutter
  class EarlierTags
    include Enumerable

    def initialize(tags, ancestry)
      @tags = tags
      @ancestry = ancestry
    end

    def each(&)
      # Lazy, highest version first, so that it asks whether a tag comes
      # before the commit only until it finds what it looks for.
      @tags.highest_first.lazy.select { @ancestry.before?(it.commit) }.each(&)
    end

    def reached?(tagged) = @ancestry.holds?(tagged.commit)
  end
end
