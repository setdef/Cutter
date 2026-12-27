# frozen_string_literal: true

require_relative "dated_section"
require_relative "dated_section_file"
require_relative "release_listing"

module Cutter
  class RecordedSections
    def initialize(changelog, history)
      @changelog = changelog
      @history = history
    end

    def at(commit) = RecordedSections.new(@changelog.at(commit), @history.at(commit))

    def unreleased = @changelog.changes.to_a

    def listing(version) = SectionListing.of(DatedSectionFile.new(@changelog, version))

    def late(edits)
      # An entry that is under Unreleased too is released from there.
      texts = unreleased.map(&:text)
      sections.flat_map { it.late(edits) }.reject { texts.include?(it.entry.text) }
    end

    def added = sections.flat_map(&:added)

    private

    def sections
      release = @history.latest_released
      release ? compared(at(release.commit)) : []
    end

    def compared(newest)
      @history.tagged(@changelog.versions).map do |tagged|
        listing = newest.listing(tagged.version) || ReleaseListing.new(at(tagged.commit))
        DatedSection.new(@changelog, tagged, listing)
      end
    end
  end
end
