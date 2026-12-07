# frozen_string_literal: true

require_relative "no_untagged_release"
require_relative "toggles"
require_relative "untagged_packages"
require_relative "untagged_release"

module Cutter
  module UntaggedReleases
    def self.of(env, github, previews)
      return NoUntaggedRelease.new unless env.settings.release_without_tag?

      previews.one? ? of_one(env, github, previews.fetch(0)) : of_several(env, github, previews)
    end

    def self.of_several(env, github, previews)
      # A caller that relied on 0.10.1 pushes each package's tag, so a run
      # for trunk releases each package whose changelog calls for a version
      # only once a breaking release turns the toggle on.
      return NoUntaggedRelease.several(previews) unless Toggles.on?(:untagged_packages)

      UntaggedPackages.new(env, github, previews)
    end

    def self.of_one(env, github, preview)
      tag = preview.releasable
      tag ? UntaggedRelease.new(env, github, preview, tag) : NoUntaggedRelease.new
    end
  end
end
