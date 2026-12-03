# frozen_string_literal: true

require_relative "changelog_file"
require_relative "recorded_tag"
require_relative "stable_branch"
require_relative "unfinished"

module Cutter
  class LatestRelease
    def initialize(github, project, news)
      @github = github
      @project = project
      @news = news
      @trunk = nil
    end

    def unfinished
      released = @news.released
      # A changelog that Cutter can't read shows no heading, and the record
      # step could write none into it either.
      return if !released || trunk.problem

      recorded = RecordedTag.new(@github, released.tag, trunk, StableBranch.new(@github, released, @project))
      Unfinished.new(released, recorded.unfinished) unless recorded.finished?
    end

    private

    def trunk = @trunk ||= ChangelogFile.new(@github, @project.changelog, "trunk")
  end
end
