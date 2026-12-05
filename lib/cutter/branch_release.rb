# frozen_string_literal: true

require_relative "untagged_releases"
require_relative "version_commit"
require_relative "version_writes"

module Cutter
  class BranchRelease
    def initialize(env, github, previews, checkouts)
      @env = env
      @github = github
      @previews = previews
      @checkouts = checkouts
    end

    def release(step, err) = chosen.release(step, err)

    private

    def chosen
      # A version its files don't state is written first, and released from
      # that commit's run, whether or not this run would release it.
      writes = VersionWrites.needed(@github, @previews, @env.fetch("GITHUB_SHA"))
      return UntaggedReleases.of(@env, @github, @previews) if writes.empty?

      VersionCommit.new(@env, @github, writes, @checkouts)
    end
  end
end
