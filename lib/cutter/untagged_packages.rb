# frozen_string_literal: true

require_relative "holds"
require_relative "package_releases"
require_relative "shared_artifact"
require_relative "untagged_release"

module Cutter
  class UntaggedPackages
    def initialize(env, github, previews, branch_hold)
      @env = env
      @github = github
      @previews = previews
      @branch_hold = branch_hold
    end

    def release(step, err)
      report = PackageReleases.new
      holds = released(report, err)
      report.write(step, @env.fetch("GITHUB_SHA"))
      Holds.new(holds)
    end

    private

    def released(report, err)
      share = SharedArtifact.new(@env.settings.packages, @github)
      # Each package is released on its own, so one that a check holds back
      # holds back no other.
      @previews.filter_map do |preview|
        tag = preview.releasable
        UntaggedRelease.new(@env, @github, preview, tag, @branch_hold).release_to(report, err, share) if tag
      end
    end
  end
end
