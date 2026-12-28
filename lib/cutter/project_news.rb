# frozen_string_literal: true

require_relative "ancestry"
require_relative "changelog_file"
require_relative "full_tags"
require_relative "history"
require_relative "new_changes"
require_relative "next_ancestry"
require_relative "prerelease_news"
require_relative "project_tags"

module Cutter
  class ProjectNews
    def initialize(github, project)
      @github = github
      @project = project
    end

    def at(commit, tag = nil)
      full = full(Ancestry.new(@github, commit))
      # A release without a prerelease part goes by the releases without one
      # alone, whatever pre-release came before it.
      tag && !tag.prerelease? ? full : every(full)
    end

    def after(commit) = every(full(NextAncestry.new(@github, commit)))

    private

    def full(ancestry)
      commit = ancestry.commit
      history = History.new(@github, commit, FullTags.new(@github, @project), ancestry)
      NewChanges.new(ChangelogFile.new(@github, @project.changelog, commit), history)
    end

    def every(full)
      @project.prereleases? ? PrereleaseNews.new(full, ProjectTags.new(@github, @project)) : full
    end
  end
end
