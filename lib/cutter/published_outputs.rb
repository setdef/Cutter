# frozen_string_literal: true

require "json"

module Cutter
  class PublishedOutputs
    def self.releases(published)
      # A later job of a repository of several packages looks a package's
      # release up by its tag prefix, as a build looks up its version.
      JSON.generate(published.to_h(&:entry))
    end

    def initialize(tagged)
      @tagged = tagged
    end

    def to_h
      { **@tagged.outputs, published: true, record: @tagged.recorded?, releases: PublishedOutputs.releases([@tagged]) }
    end

    def said = "Published the release #{@tagged.tag} of #{@tagged.commit}."
  end
end
