# frozen_string_literal: true

module Cutter
  class RawChanges
    # What `git diff-tree -z` writes of a file whose text alone changed: one
    # mode for both sides, and M.
    REWRITTEN = /\A:(100\d{3}) \1 \h+ \h+ M\z/

    def initialize(listing)
      @changes = listing.split("\0").each_slice(2).to_a
    end

    def rewritten
      # A file added, deleted, or renamed, or whose mode changed, is more than
      # a line written anew.
      @changes.map { |_, path| path.to_s } if @changes.all? { |change, _| REWRITTEN.match?(change.to_s) }
    end
  end
end
