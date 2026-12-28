# frozen_string_literal: true

require "time"
require_relative "changelog"
require_relative "entries_since"
require_relative "project_news"
require_relative "project_tags"
require_relative "release_record"

module Cutter
  class DatedNews
    # What a release's commit says of it: its section of the changelog, or,
    # for a beta, which has none, what is new since the release before.
    HEADING = /\A## \[(?<version>[^\]]+)\] - (?<date>\d{4}-\d\d-\d\d)\s*\z/

    def initialize(github, project, tagged)
      @github = github
      @project = project
      @tagged = tagged
    end

    # @dynamic project, tagged
    attr_reader :project, :tagged

    def problem
      version = tag.version
      return if tag.prerelease? || changelog.released?(version)

      "#{@project.changelog} at #{@tagged.short} has no ## [#{version}] heading, so Cutter doesn't release #{tag}"
    end

    def changes = tag.prerelease? ? news.changes : changelog.dated(tag.version)

    def matched(later, commit)
      # A release that has its section lists nothing under `## [Unreleased]`.
      tag.prerelease? ? news.matched(later, commit) : EntriesSince.nothing(later)
    end

    def previous = news.previous

    def record(repository_url)
      # A pre-release has no section to copy.
      date&.then { CopiedRecord.new(tag:, date: it, news: self, repository_url:) }
    end

    def latest? = tag.latest?(ProjectTags.new(@github, @project))

    private

    def date
      found = text.lines(chomp: true).filter_map { HEADING.match(it) }.find { it[:version] == tag.version.to_s }
      Time.iso8601("#{found[:date]}T00:00:00Z") if found
    end

    def tag = @tagged.tag

    def news = @news ||= ProjectNews.new(@github, @project).at(@tagged.commit, tag)

    def changelog = @changelog ||= Changelog.new(text)

    def text = @text ||= @github.file(@project.changelog, @tagged.commit).to_s
  end
end
