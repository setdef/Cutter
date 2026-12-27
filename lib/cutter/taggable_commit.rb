# frozen_string_literal: true

require_relative "changelog_calls"
require_relative "release_branch"
require_relative "unmade_tag"

module Cutter
  class TaggableCommit
    # @dynamic sha
    attr_reader :sha

    def initialize(github, sha, line)
      @github = github
      @sha = sha
      @line = line
    end

    def release(news, project) = named(news) || called(news, project.tag_of(ChangelogCalls.at(news, @line).version))

    def problem(tag, news)
      return "the tag #{tag} exists already" if news.history.taken?(tag)
      return "it is #{tag.off_branch}" unless ReleaseBranch.new(@github, tag, @sha).name

      # A release that is out already is no version the run would release.
      @line.problem(tag)&.then { it unless named(news) }
    end

    private

    def called(news, tag)
      # A tag that an earlier try of the run made is where that try put it.
      news.history.on_commit.find { it.tag.to_s == tag.to_s } || UnmadeTag.new(tag, @sha)
    end

    def named(news)
      # A release GitHub published of a tag on this commit, a pre-release
      # Cutter made or a tag a person pushed, is this commit's release, so a
      # run again at the commit finds it finished, as for any release, and
      # never names a version the commit doesn't release. A tag of 1.0.0 is
      # that before its release too, so a run that ends before the run for
      # the tag names the same version as one that ends after it.
      news.history.on_commit.find { it.first_stable? || it.published?(@github) }
    end
  end
end
