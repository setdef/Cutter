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
      late(edits).partition { changes.include?(it.entry) }
    end

    def late(edits)
      # An entry that is under Unreleased too is released from there.
      sections = RecordedSections.new(@changelog, @history)
      unreleased = sections.unreleased.map(&:text)
      sections.late(edits).reject { unreleased.include?(it.entry.text) }
    end
  end
end
