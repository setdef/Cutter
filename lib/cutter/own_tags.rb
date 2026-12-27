# frozen_string_literal: true

module Cutter
  class OwnTags
    def initialize(tags, ancestry, latest)
      @tags = tags
      @ancestry = ancestry
      # A version commit's tag has a version above the release before its
      # parent, so only a tag above that one costs a request.
      version = latest&.version
      @above = version ? tags.above(version) : tags.highest_first
    end

    def include?(tagged)
      # A version commit on this one has nothing over it but the version, so
      # its tag is this commit's release.
      other = tagged.commit
      @ancestry.at?(other) || (@above.include?(tagged) && @ancestry.over?(other))
    end

    def to_a = @tags.highest_first.select { include?(it) }

    def later = @above.find { !include?(it) && @ancestry.after?(it.commit) && yield(it) }
  end
end
