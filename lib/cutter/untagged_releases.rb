# frozen_string_literal: true

require_relative "no_untagged_release"
require_relative "untagged_packages"
require_relative "untagged_release"

module Cutter
  class UntaggedReleases
    def initialize(env, github, branch_hold)
      @env = env
      @github = github
      @branch_hold = branch_hold
    end

    def of(previews)
      return NoUntaggedRelease.new unless @env.settings.release_without_tag?

      # A run for trunk previews each package of several, and releases each
      # one whose changelog calls for a version.
      previews.one? ? of_one(previews.fetch(0)) : UntaggedPackages.new(@env, @github, previews, @branch_hold)
    end

    private

    def of_one(preview)
      tagged = preview.releasable
      tagged ? UntaggedRelease.new(@env, @github, preview, tagged, @branch_hold) : NoUntaggedRelease.new
    end
  end
end
