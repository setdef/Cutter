# frozen_string_literal: true

require_relative "branch_hold"
require_relative "builds"
require_relative "lost_record"
require_relative "untagged_releases"
require_relative "version_commit"

module Cutter
  class BranchRelease
    def initialize(env, github, previews, checkouts)
      @env = env
      @github = github
      @previews = previews
      @checkouts = checkouts
    end

    def release(step, err) = (lost || chosen).release(step, err)

    private

    def branch_hold = BranchHold.new(@env, @github, @checkouts)

    def lost = (LostRecord.new(@env, @github).then { it if it.lost? } if @previews.any?(&:releasable))

    def chosen
      # A version its files don't state is written first, and released from
      # that commit's run, whether or not this run would release it.
      hold = branch_hold
      build = Builds.new(@env, @github, hold).of(@previews)
      writes = build.writes(@previews)
      return UntaggedReleases.new(@env, @github, hold, build).of(@previews) if writes.empty?

      VersionCommit.new(@env, @github, writes, @checkouts)
    end
  end
end
