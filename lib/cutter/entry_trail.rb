# frozen_string_literal: true

module Cutter
  class EntryTrail
    def initialize(changelog, edits)
      @changelog = changelog
      @edits = edits
    end

    def listed = @changelog.changes.to_a

    def followed = @edits.reduce(listed) { |entries, commit| reworded(entries, commit) }

    private

    def reworded(entries, commit)
      replacements = changes(commit.sha).against(changes(commit.parent)).replacements
      replacements.reduce(entries) { |held, replacement| replacement.within(held) }
    end

    def changes(commit) = @changelog.at(commit).changes
  end
end
