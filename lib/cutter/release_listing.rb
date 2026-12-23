# frozen_string_literal: true

require_relative "section_listing"

module Cutter
  class ReleaseListing < SectionListing
    def initialize(changelog, tagged, history)
      commit = tagged.commit
      @changelog = changelog.at(commit)
      @history = history.at(commit)
      super(@changelog.changes.to_a)
    end

    def of(section)
      extra = added(section)
      return super if extra.empty?

      # A section that shares nothing with what its release listed is
      # history a person wrote afterward, not the record of the release.
      extra.size == section.size ? section : [*super, *late]
    end

    private

    def late
      # The release also listed the entries added late to the sections before
      # it, which its commit doesn't have under Unreleased.
      DatedSection.all(@changelog, @history).flat_map(&:added)
    end
  end
end
