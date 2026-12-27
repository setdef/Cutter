# frozen_string_literal: true

require "json"
require_relative "version"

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

    def could_have?(changes, before) = changes.version_after(before.version) <= version

    def short = @commit[0, 7].to_s

    def outputs = { commit: @commit, version:, tag: @tag }

    def handed = { "record-tag": @tag, "record-commit": @commit }

    def published = { **outputs, published: true, record: recorded?, releases: Tagged.releases([self]) }

    def recorded? = !@tag.prerelease?

    def standing?(github)
      # A tag of a pre-release that GitHub has no release of never becomes
      # one: its number counts toward the next, so the run for the tag calls
      # for the number after it, and so does every run for a branch. A tag
      # of any other version may still be released by the run for it.
      !@tag.prerelease? || published?(github)
    end

    def published?(github) = github.release?(@tag.to_s)

    def fully_released?(github) = !@tag.prerelease? && published?(github)

    def first_stable? = version == Version::STABLE

    def unpublished_stable?(github) = first_stable? && !published?(github)

    def said = "Published the release #{@tag} of #{@commit}."

    def entry = [@tag.prefix, { tag: @tag.to_s, version: version.to_s, commit: @commit }]
  end
end
