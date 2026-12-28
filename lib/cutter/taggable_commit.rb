# frozen_string_literal: true

require_relative "changelog_calls"
require_relative "release_branch"
require_relative "tagged"

module Cutter
  class TaggableCommit
    # @dynamic sha
    attr_reader :sha

    def initialize(github, sha, line)
      @github = github
      @sha = sha
      @line = line
    end

    def release(news, project) = Tagged.new(project.tag_of(ChangelogCalls.at(news, @line).version), @sha)

    def problem(tag, news)
      return "the tag #{tag} exists already" if news.history.taken?(tag)
      return "it is #{tag.off_branch}" unless ReleaseBranch.new(@github, tag, @sha).name

      @line.problem(tag)
    end
  end
end
