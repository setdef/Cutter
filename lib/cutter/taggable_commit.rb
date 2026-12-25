# frozen_string_literal: true

require_relative "changelog_calls"
require_relative "release_branch"

module Cutter
  class TaggableCommit
    # @dynamic sha
    attr_reader :sha

    def initialize(github, sha)
      @github = github
      @sha = sha
    end

    def release_tag(news, project)
      # A release GitHub published of a tag on this commit, a pre-release
      # Cutter made or a tag a person pushed, is this commit's release, so a
      # run again at the commit finds it finished, as for any release, and
      # never names a version the commit doesn't release. A tag of 1.0.0 is
      # that before its release too, so a run that ends before the run for
      # the tag names the same version as one that ends after it.
      named = news.history.on_commit.find { it.first_stable? || it.published?(@github) }
      named ? named.tag : project.tag_of(ChangelogCalls.of(news).version)
    end

    def problem(tag, news)
      return "the tag #{tag} exists already" if news.history.taken?(tag)

      "it is #{tag.off_branch}" unless ReleaseBranch.new(@github, tag, @sha).name
    end
  end
end
