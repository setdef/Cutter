# frozen_string_literal: true

require_relative "branch_hold"
require_relative "hold"
require_relative "no_untagged_release"
require_relative "passed_jobs"
require_relative "version_push"
require_relative "version_write"

module Cutter
  class VersionCommit
    def initialize(env, github, writes, checkouts)
      @env = env
      @github = github
      @writes = writes
      @checkouts = checkouts
    end

    def release(step, _err)
      # Nothing is fetched or pushed while anything holds the release.
      held = @writes.lazy.filter_map { it.held(commit, @github) }.first
      held || settled(step, @writes.partition(&:ahead?))
    end

    private

    def settled(step, split)
      # A version a person raised past the preview is theirs, and no run
      # lowers it.
      ahead, behind = split
      ahead.each { step.notice(it.ahead_said(commit)) }
      behind.empty? ? NoUntaggedRelease::QUIET : unpassed(behind) || pushed(step, behind)
    end

    def pushed(step, behind)
      # A package whose change is reverted holds back no other.
      branch_hold = BranchHold.new(@env, @github, @checkouts)
      kept = behind.reject { it.reverted?(step, branch_hold) }
      kept.empty? ? NoUntaggedRelease::QUIET : VersionPush.new(@env, @github, @checkouts).hold(kept)
    end

    def unpassed(behind)
      # One request, for the first version, which the message names.
      own = Integer(@env.fetch("CUTTER_CHECK_RUN_ID"))
      PassedJobs.new(@github, own, behind.fetch(0).tag).problem&.then { Hold.warning(it) }
    end

    def commit = @env.fetch("GITHUB_SHA")
  end
end
