# frozen_string_literal: true

require_relative "project_tags"

module Cutter
  class History
    def initialize(github, commit, project, tags = ProjectTags.new(github, project))
      @github = github
      @commit = commit
      @tags = tags
      @ancestry = {}
    end

    # @dynamic commit
    attr_reader :commit

    def latest = earlier.first

    def latest_released
      # In an array, since nil is an answer to keep too.
      (@latest_released ||= [earlier.find { @github.release?(it.tag.to_s) }]).first
    end

    def taken?(tag) = @tags.elsewhere?(tag, @commit)

    def on_commit = @tags.highest_first.select { it.commit == @commit && it.standing?(@github) }

    def later
      # A tag on a later commit has a version above the release before this
      # one, so only those cost a request.
      version = latest&.version
      above = version ? @tags.above(version) : @tags.highest_first
      above.find { after?(it.commit) && it.standing?(@github) }
    end

    private

    def earlier
      # Lazy, highest version first, so that it asks whether a tag comes
      # before the commit only until it finds what it looks for.
      @tags.highest_first.lazy.select { ancestor?(it.commit) }
    end

    def after?(commit) = commit != @commit && @github.ancestor?(@commit, commit)

    def ancestor?(commit)
      # A tag on the commit itself, such as a tag pushed again with the
      # right version, comes before it in no history.
      commit != @commit && @ancestry.fetch(commit) { @ancestry[commit] = @github.ancestor?(commit, @commit) }
    end
  end
end
