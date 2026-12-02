# frozen_string_literal: true

require_relative "release_branch"

module Cutter
  class TaggableCommit
    # @dynamic sha
    attr_reader :sha

    def initialize(github, sha)
      @github = github
      @sha = sha
    end

    def problem(tag, news)
      return "the tag #{tag} exists already" if news.taken?(tag)

      "it is #{tag.off_branch}" unless ReleaseBranch.new(@github, tag, @sha).name
    end
  end
end
