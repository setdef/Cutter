# frozen_string_literal: true

require_relative "ancestry"
require_relative "earlier_tags"

module Cutter
  class History
    def initialize(github, commit, tags, ancestry = Ancestry.new(github, commit))
      @github = github
      @commit = commit
      @tags = tags
      @ancestry = ancestry
    end

    # @dynamic commit, tags
    attr_reader :commit, :tags

    def at(commit) = History.new(@github, commit, @tags)

    def among(tags) = History.new(@github, @commit, tags, @ancestry)

    def tagged(versions) = @tags.highest_first.select { versions.include?(it.version.to_s) }

    def earlier = EarlierTags.new(@tags, @ancestry)

    def latest = earlier.first

    def latest_released
      # In an array, since nil is an answer to keep too.
      (@latest_released ||= [earlier.find { @github.release?(it.tag.to_s) }]).first
    end

    def taken?(tag) = tagged([tag.version.to_s]).any?
  end
end
