# frozen_string_literal: true

require_relative "changelog_file"
require_relative "counted_tag"
require_relative "history"
require_relative "late_entries"
require_relative "since_release"

module Cutter
  class NewChanges
    def self.at(github, project, commit) = project.news_at(github, commit)

    def initialize(changelog, history)
      @changelog = changelog
      @history = history
      @since = nil
    end

    # @dynamic history
    attr_reader :history

    def problem = unreadable || since.nothing_new

    def unreadable = @changelog.problem

    def matched(later, commit) = @changelog.matched(later, commit)

    def changes = since.fresh

    def changes_since_tag
      tag = CountedTag.new(@changelog, @history).find
      tag.equal?(released) ? changes : since_release(tag).fresh
    end

    def doubt = since.doubt

    def doubted = since.doubted

    def described = since.described

    def previous = @history.latest

    def commit = @history.commit

    def to_s = @changelog.to_s

    def released = @history.latest_released

    private

    def since = @since ||= since_release(released)

    def since_release(release) = SinceRelease.new(@changelog, release, LateEntries.new(@changelog, @history))
  end
end
