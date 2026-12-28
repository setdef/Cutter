# frozen_string_literal: true

require_relative "github/error"
require_relative "planned_tag"
require_relative "publication"
require_relative "requests_left"
require_relative "stable_branch"

module Cutter
  class PlannedRelease
    def initialize(github, news, artifact)
      @github = github
      @news = news
      @artifact = artifact
      @published = false
    end

    # @dynamic news
    attr_reader :news

    def tagged = @news.tagged

    def tag = tagged.tag

    def published? = @published ||= @github.release?(tag.to_s)

    def problem = (@news.problem || @artifact.problem unless published?)

    def stable = StableBranch.new(@github, tagged, @news.project)

    def adds?(commit)
      # The release before had every commit in its history.
      [@news.previous].compact.none? { @github.contains?(it.commit, commit) }
    end

    def make(repository, log)
      RequestsLeft.new(@github.allowance, tagged, @artifact.assets.size).check
      PlannedTag.new(@github, tagged).make || publish(repository, log)
    rescue GitHub::Error
      # GitHub gives a later try the same answer to what it refuses, so a
      # person hears of it, and anything else clears with time.
      GitHub::Error.refusal(GitHub::Error.caught)
    end

    private

    def publish(repository, log)
      Publication.new(@github, @news, @artifact).put(repository, log)
      @published = true
      nil
    end
  end
end
