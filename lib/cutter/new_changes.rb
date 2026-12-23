# frozen_string_literal: true

require_relative "changelog_file"
require_relative "history"
require_relative "since_release"

module Cutter
  class NewChanges
    def self.at(github, project, commit) = project.news_at(github, commit)

    def initialize(changelog, history)
      @changelog = changelog
      @history = history
      @since = nil
    end

    def problem = unreadable || since.nothing_new

    def unreadable = @changelog.problem

    def matched(later, commit) = @changelog.matched(later, commit)

    def changes = since.fresh

    def doubt = since.doubt

    def described = since.described

    def previous = @history.latest

    def commit = @history.commit

    def taken?(tag) = @history.taken?(tag)

    def on_commit = @history.on_commit

    def later = @history.later

    def to_s = @changelog.to_s

    def released = @history.latest_released

    private

    def since = @since ||= SinceRelease.new(@changelog, released)
  end
end
