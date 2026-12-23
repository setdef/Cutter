# frozen_string_literal: true

require_relative "dated_section_file"
require_relative "dated_trail"
require_relative "entries_since"
require_relative "late_entry"

module Cutter
  class DatedSection
    def initialize(changelog, tagged, listing)
      @file = DatedSectionFile.new(changelog, tagged.version)
      @tag = tagged.tag
      @listing = listing
    end

    def late(edits)
      section = @file.changes
      listed = @listing.of(section.to_a)
      EntriesSince.new(section, DatedTrail.new(@file, edits, listed)).fresh.map { LateEntry.new(it, @tag) }
    end

    def added = @listing.added(@file.changes.to_a)
  end
end
