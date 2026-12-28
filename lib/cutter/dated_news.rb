# frozen_string_literal: true

require_relative "entries_since"
require_relative "no_trail"
require_relative "project_news"
require_relative "release_record"
require_relative "release_section"

module Cutter
  class DatedNews
    def initialize(github, project, tagged)
      @github = github
      @project = project
      @tagged = tagged
      # A release that has its section lists nothing under `## [Unreleased]`,
      # so nothing there leads back to it.
      @trail = NoTrail.new
    end

    # @dynamic project, tagged
    attr_reader :project, :tagged

    def problem
      return if tag.prerelease? || section.there?

      "#{@project.changelog} at #{@tagged.short} has no ## [#{tag.version}] heading, so Cutter doesn't release #{tag}"
    end

    def changes = tag.prerelease? ? news.changes : section.changes

    def matched(later, _commit) = EntriesSince.new(later, @trail)

    def previous = news.previous

    def record(repository_url)
      # A pre-release has no section to copy.
      section.date&.then { CopiedRecord.new(tag:, date: it, news: self, repository_url:) }
    end

    private

    def tag = @tagged.tag

    def news = @news ||= ProjectNews.new(@github, @project).at(@tagged.commit, tag)

    def section
      @section ||= ReleaseSection.new(@github.file(@project.changelog, @tagged.commit).to_s, tag.version)
    end
  end
end
