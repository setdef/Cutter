# frozen_string_literal: true

require "json"

module Cutter
  class PublishedOutputs
    # The outputs of a run that published no release, or several.
    NOTHING = { commit: "", version: "", tag: "" }.freeze

    def initialize(published)
      @published = published
    end

    def said = @published.map { "Published the release #{it.tag} of #{it.commit}." }

    def to_h
      sole = @published.one? ? @published.fetch(0).outputs : NOTHING
      # A later job of a repository of several packages looks a package's
      # release up by its tag prefix, as a build looks up its version.
      { **sole, published: @published.any?, releases: JSON.generate(@published.to_h(&:entry)) }
    end
  end
end
