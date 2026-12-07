# frozen_string_literal: true

require_relative "tagged"
require_relative "unfinished"

module Cutter
  class PackageReleases
    def initialize
      @published = []
      @recorded = []
    end

    def published(tagged)
      @published << tagged
      @recorded << tagged
    end

    def unfinished(tagged, why)
      @recorded << Unfinished.new(tagged, why)
    end

    def write(step, commit)
      return if @recorded.empty?

      @recorded.each { step.summarize(it.said) }
      # The commit, version, and tag outputs hold one release, so they keep
      # the preview's empty values, and the releases output holds each.
      step.output(published: !@published.empty?, record: true, releases: Tagged.releases(@published),
                  "record-tag": @recorded.map(&:tag).join(" "), "record-commit": commit)
    end
  end
end
