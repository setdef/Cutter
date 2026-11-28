# frozen_string_literal: true

require_relative "changes"

module Cutter
  class NewChanges
    def initialize(changelog, history)
      @changelog = changelog
      @history = history
    end

    def problem = unreadable || nothing_new

    def unreadable = @changelog.problem

    def changes = @changes ||= @changelog.changes.since(listed)

    def previous_version = @history.latest&.version

    def to_s = @changelog.to_s

    private

    def released = @history.latest_released

    def listed
      before = released
      return @changelog.at(before.commit).changes if before && !@changelog.released?(before.version)

      Changes.new([])
    end

    def nothing_new
      return unless changes.empty?

      before = released
      before ? "#{self} lists nothing new since #{before.tag}" : "#{self} lists nothing under ## [Unreleased]"
    end
  end
end
