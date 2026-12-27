# frozen_string_literal: true

require_relative "late_entries"
require_relative "since_release"

module Cutter
  class CountedTag
    def initialize(changelog, history)
      @changelog = changelog
      @history = history
    end

    def find
      newest, *older = back_to_release
      newest && counted(newest, older)
    end

    private

    def counted(newest, older)
      # What counts below a tag comes first, since the tag may list again what
      # an earlier one listed and its version couldn't have.
      before, *rest = older
      return newest unless before

      below = counted(before, rest)
      could_have?(newest, before, below) ? newest : below
    end

    def back_to_release
      released = @history.latest_released
      @history.earlier.each_with_object([]) do |tag, tags|
        tags << tag
        break tags if tag.equal?(released) || @changelog.released?(tag.version)
      end
    end

    def could_have?(tag, before, counted) = tag.could_have?(listed_by(tag, counted), before)

    def listed_by(tag, counted)
      commit = tag.commit
      listing = @changelog.at(commit)
      SinceRelease.new(listing, counted, LateEntries.new(listing, @history.at(commit))).fresh
    end
  end
end
