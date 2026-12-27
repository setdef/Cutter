# frozen_string_literal: true

require_relative "holds"
require_relative "package_releases"
require_relative "shared_artifact"

module Cutter
  class UntaggedPackages
    def initialize(env, github, releases)
      @env = env
      @github = github
      @releases = releases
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
      @releases.map { it.release_to(report, err, share) }
    end
  end
end
