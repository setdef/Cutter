# frozen_string_literal: true

require_relative "ancestry"
require_relative "earlier_tags"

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

    def earlier = EarlierTags.new(@tags, @ancestry)

    def latest = earlier.first

    def latest_released
      # In an array, since nil is an answer to keep too.
      (@latest_released ||= [earlier.find { @github.release?(it.tag.to_s) }]).first
    end

    def taken?(tag) = tagged([tag.version.to_s]).any? { !here?(it) }

    def on_commit = @tags.highest_first.select { here?(it) && it.standing?(@github) }

    def later = above.find { !here?(it) && @ancestry.after?(it.commit) && it.standing?(@github) }

    private

    def here?(tagged)
      # A version commit on this one has nothing over it but the version, so
      # its tag is this commit's release.
      commit = tagged.commit
      commit == @commit || (above.include?(tagged) && @ancestry.over?(commit))
    end

    def above
      # A tag on a later commit, or on a version commit on this one, has a
      # version above the release before, so only those cost a request.
      version = latest&.version
      version ? @tags.above(version) : @tags.highest_first
    end
  end
end
