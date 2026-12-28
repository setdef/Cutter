# frozen_string_literal: true

require_relative "checksums"
require_relative "github/error"
require_relative "page"
require_relative "planned_tag"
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
      discard_drafts(log)
      @github.publish_release(tag: tag.to_s, page: page(repository), assets: @artifact.assets) do |stored|
        Checksums.new(stored).file
      end
      @published = true
      nil
    end

    def discard_drafts(log)
      @github.discard_drafts(tag.to_s).each do |id|
        log.puts("Cutter: deleted the draft release #{id} of #{tag}, which an earlier run left")
      end
    end

    def page(repository)
      Page.new("#{@news.project.name || repository} #{tag.version}", @news.changes.notes, tag, @news.latest?)
    end
  end
end
