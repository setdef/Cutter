# frozen_string_literal: true

require_relative "no_untagged_release"
require_relative "untagged_packages"
require_relative "untagged_release"

module Cutter
  module UntaggedReleases
    def self.of(env, github, previews)
      return NoUntaggedRelease.new unless env.settings.release_without_tag?

      # A run for trunk previews each package of several, and releases each
      # one whose changelog calls for a version.
      previews.one? ? of_one(env, github, previews.fetch(0)) : UntaggedPackages.new(env, github, previews)
    end

    def self.of_one(env, github, preview)
      tag = preview.releasable
      tag ? UntaggedRelease.new(env, github, preview, tag) : NoUntaggedRelease.new
    end
  end
end
