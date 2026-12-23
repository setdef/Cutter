# frozen_string_literal: true

module Cutter
  class StatedChanges
    def initialize(changelog, edits)
      @changelog = changelog
      @edits = edits
    end

    def include?(entry) = @edits.any? { |edit| !edit.documentation? && gained?(edit.ends, entry.text) }

    private

    def gained?(ends, text)
      before, after = ends.map { @changelog.at(it).count(text) }
      after.to_i > before.to_i
    end
  end
end
