# frozen_string_literal: true

require_relative "recorded_sections"
require_relative "stated_changes"

module Cutter
  class LateEntries
    def initialize(changelog, history)
      @changelog = changelog
      @history = history
      @split = nil
    end

    def fresh = stated.map(&:entry)

    def since(release)
      # A release line counts from a tag that may be above the published
      # release that late entries are judged against, and that had some.
      return fresh unless release

      earlier = @changelog.at(release.commit)
      stated.select { it.gained?(earlier, @changelog) }.map(&:entry)
    end

    def counted = stated.map { it.counted(@changelog) }

    def doubted = split.last

    private

    def stated = split.first

    def split
      @split ||= begin
        release = @history.latest_released
        release ? judged(@changelog.edits_since(release.commit)) : [[], []]
      end
    end

    def judged(edits)
      changes = StatedChanges.new(@changelog, edits)
      RecordedSections.new(@changelog, @history).late(edits).partition { changes.include?(it.entry) }
    end
  end
end
