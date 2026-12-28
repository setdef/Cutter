# frozen_string_literal: true

require_relative "new_changes"
require_relative "version"

module Cutter
  class PrereleaseNews < NewChanges
    def initialize(full, tags)
      super(full.changelog, full.history.among(tags))
      @full = full
      @tags = tags
    end

    def previous
      # The version and the notes come from the release before without a
      # prerelease part, since a pre-release has no record, and its entries
      # stay under Unreleased for the release of its major version.
      @full.previous
    end

    def written = @full.written

    def changes = @full.changes

    def changes_since_tag = @full.changes_since_tag

    def next_prerelease(version)
      # Numbered from every tag of the project, so a tag whose run stopped
      # uses its number up, as a stopped tag uses its version up.
      pattern = /\A#{Regexp.escape(version.to_s)}-beta\.(\d+)\z/
      taken = @tags.highest_first.filter_map { it.version.to_s[pattern, 1]&.to_i }
      Version.parse("#{version}-beta.#{(taken.max || 0) + 1}")
    end
  end
end
