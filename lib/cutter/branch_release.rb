# frozen_string_literal: true

require_relative "branch_hold"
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

    def branch_hold = BranchHold.new(@env, @github, @checkouts)

    def chosen
      # A version its files don't state is written first, and released from
      # that commit's run, whether or not this run would release it.
      writes = VersionWrites.needed(@github, @previews, @checkouts.call(@env.fetch("GITHUB_REF_NAME")))
      return UntaggedReleases.new(@env, @github, branch_hold).of(@previews) if writes.empty?

      VersionCommit.new(@env, @github, writes, @checkouts)
    end
  end
end
