# frozen_string_literal: true

require_relative "published_outputs"
require_relative "unfinished"

module Cutter
  class PackageReleases
    def initialize
      @published = []
      @recorded = []
      @said = []
    end

    def published(tagged)
      @published << tagged
      @said << PublishedOutputs.new(tagged)
      @recorded << tagged if tagged.recorded?
    end

    def unfinished(tagged, why)
      unfinished = Unfinished.new(tagged, why)
      @recorded << unfinished
      @said << unfinished
    end

    def write(step)
      return if @said.empty?

      @said.each { step.summarize(it.said) }
      # The commit, version, and tag outputs hold one release, so they keep
      # the preview's empty values, and the releases output holds each.
      step.output(published: !@published.empty?, record: !@recorded.empty?,
                  releases: PublishedOutputs.releases(@published),
                  "record-tag": @recorded.map(&:tag).join(" "), "record-commit": @recorded.map(&:commit).join(" "))
    end
  end
end
