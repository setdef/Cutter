# frozen_string_literal: true

require_relative "section_listing"

module Cutter
  class ReleaseListing < SectionListing
    def initialize(sections)
      super(sections.unreleased)
      @sections = sections
    end

    def of(section)
      extra = added(section)
      return super if extra.empty?

      # A section that shares nothing with what its release listed is
      # history a person wrote afterward, not the record of the release.
      return section if extra.size == section.size

      # The release also listed the entries added late to the sections before
      # it, which its commit doesn't have under Unreleased.
      [*super, *@sections.added]
    end
  end
end
