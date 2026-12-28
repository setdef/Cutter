# frozen_string_literal: true

require_relative "version"

module Cutter
  class Tagged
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

    def entry = [@tag.prefix, { tag: @tag.to_s, version: version.to_s, commit: @commit }]

    def published?(github) = github.release?(@tag.to_s)

    def fully_released?(github) = !@tag.prerelease? && published?(github)

    def first_stable? = version == Version::STABLE

    def unpublished_stable?(github) = first_stable? && !published?(github)
  end
end
