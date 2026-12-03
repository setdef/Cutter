# frozen_string_literal: true

require_relative "no_untagged_release"
require_relative "untagged_release"

module Cutter
  module UntaggedReleases
    def self.of(env, github, previews)
      return NoUntaggedRelease.new unless env.fetch("CUTTER_RELEASE_WITHOUT_TAG") == "true"

      # One run's outputs and record step hold one release, so a run for a
      # branch releases its commit for one project alone.
      previews.one? ? of_one(env, github, previews.fetch(0)) : NoUntaggedRelease.several(previews)
    end

    def self.of_one(env, github, preview)
      tag = preview.releasable
      tag ? UntaggedRelease.new(env, github, preview, tag) : NoUntaggedRelease.new
    end
  end
end
