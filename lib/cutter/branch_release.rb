# frozen_string_literal: true

require_relative "branch_hold"
require_relative "builds"
require_relative "holds"
require_relative "lost_record"
require_relative "untagged_releases"
require_relative "version_commit"
require_relative "version_push"
require_relative "write_check"

module Cutter
  class BranchRelease
    def initialize(env, github, previews, checkouts)
      @env = env
      @github = github
      @previews = previews
      @checkouts = checkouts
    end

    def release(step, err) = Holds.new(steps.flat_map { it.release(step, err).parts })

    private

    def steps
      lost = LostRecord.new(@env, @github)
      @previews.any?(&:releasable) && lost.lost? ? [lost] : built(BranchHold.new(@env, @github, @checkouts))
    end

    def built(branch_hold)
      # A version its files don't state is written, and released from that
      # commit's run, whether or not this run would release it.
      #
      # The releases come first. Only this run has the files that it built,
      # and any later run can write a version. The version commit starts CI,
      # and that run goes by the tags that are out by then.
      build = Builds.new(@env, @github, branch_hold).of(@previews)
      writes = build.writes(@previews)
      [UntaggedReleases.new(@env, @github, branch_hold, build).of(@previews, writes.map(&:preview)),
       VersionCommit.new(writes, WriteCheck.new(@env, @github, branch_hold),
                         VersionPush.new(@env, @github, @checkouts))]
    end
  end
end
