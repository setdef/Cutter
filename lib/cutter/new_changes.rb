# frozen_string_literal: true

require_relative "changelog_call"
require_relative "changelog_file"
require_relative "history"
require_relative "since_release"

module Cutter
  class NewChanges
    def self.at(github, project, commit)
      new(ChangelogFile.new(github, project.changelog, commit), History.new(github, commit, project)) do |news|
        project.call(github, news)
      end
    end

    def initialize(changelog, history, &calling)
      @changelog = changelog
      @history = history
      @calling = calling || ->(news) { ChangelogCall.new(news) }
      @since = nil
      @call = nil
    end

    def problem = unreadable || since.nothing_new

    def unreadable = @changelog.problem

    def listed = @changelog.changes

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

    def latest_build(version) = @history.latest_build(version)

    def call = @call ||= @calling.call(self)

    private

    def since = @since ||= SinceRelease.new(@changelog, released)
  end
end
