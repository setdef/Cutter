# frozen_string_literal: true

require_relative "ancestry"

module Cutter
  class History
    def initialize(github, commit, tags)
      @github = github
      @commit = commit
      @tags = tags
      @ancestry = Ancestry.new(github, commit)
    end

    # @dynamic commit, tags
    attr_reader :commit, :tags

    def at(commit) = History.new(@github, commit, @tags)

    def tagged(versions) = @tags.highest_first.select { versions.include?(it.version.to_s) }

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
      above.find { @ancestry.after?(it.commit) && it.standing?(@github) }
    end

    private

    def earlier
      # Lazy, highest version first, so that it asks whether a tag comes
      # before the commit only until it finds what it looks for.
      @tags.highest_first.lazy.select { @ancestry.before?(it.commit) }
    end
  end
end
