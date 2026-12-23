# frozen_string_literal: true

require_relative "dated_section_file"
require_relative "dated_trail"
require_relative "entries_since"
require_relative "release_listing"

module Cutter
  class DatedSection
    def self.all(changelog, history)
      release = history.latest_released
      return [] unless release

      base = changelog.at(release.commit)
      history.tagged(changelog.versions).map { new(changelog, base, it, history) }
    end

    def initialize(changelog, base, tagged, history)
      version = tagged.version
      @file = DatedSectionFile.new(changelog, version)
      @tagged = tagged
      @listing = SectionListing.of(DatedSectionFile.new(base, version)) ||
                 ReleaseListing.new(changelog, tagged, history)
    end

    def tag = @tagged.tag

    def late(edits)
      section = @file.changes
      EntriesSince.new(section, DatedTrail.new(@file, edits, @listing.of(section.to_a))).fresh
    end

    def added = @listing.added(@file.changes.to_a)
  end
end
