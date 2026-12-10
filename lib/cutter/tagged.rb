# frozen_string_literal: true

require "json"

module Cutter
  class Tagged
    def self.releases(published)
      # A later job of a repository of several packages looks a package's
      # release up by its tag prefix, as a build looks up its version.
      JSON.generate(published.to_h(&:entry))
    end

    # @dynamic tag, commit
    attr_reader :tag, :commit

    def initialize(tag, commit)
      @tag = tag
      @commit = commit
    end

    def version = @tag.version

    def outputs = { commit: @commit, version:, tag: @tag }

    def handed = { "record-tag": @tag, "record-commit": @commit }

    def published = { **outputs, published: true, record: recorded?, releases: Tagged.releases([self]) }

    def recorded? = !@tag.prerelease?

    def said = "Published the release #{@tag} of #{@commit}."

    def entry = [@tag.prefix, { tag: @tag.to_s, version: version.to_s, commit: @commit }]
  end
end
