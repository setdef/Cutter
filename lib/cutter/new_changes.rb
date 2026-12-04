# frozen_string_literal: true

require_relative "changelog_file"
require_relative "changes"
require_relative "history"

module Cutter
  class NewChanges
    def self.at(github, project, commit)
      new(ChangelogFile.new(github, project.changelog, commit), History.new(github, commit, project))
    end

    def initialize(changelog, history)
      @changelog = changelog
      @history = history
    end

    def problem = unreadable || nothing_new

    def unreadable = @changelog.problem

    def listed = @changelog.changes

    def changes = @changes ||= listed.against(released_before).fresh

    def previous_version = @history.latest&.version

    def taken?(tag) = @history.taken?(tag)

    def on_commit = @history.on_commit

    def later = @history.later

    def to_s = @changelog.to_s

    def released = @history.latest_released

    private

    def released_before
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
