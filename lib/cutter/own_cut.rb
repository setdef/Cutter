# frozen_string_literal: true

require_relative "cut_candidate"
require_relative "new_cut"
require_relative "own_build"
require_relative "own_holds"
require_relative "passed_jobs"

module Cutter
  class OwnCut
    def initialize(env, github, branch_hold)
      @env = env
      @github = github
      @cut = NewCut.new(github, commit, env.settings.packages)
      @holds = OwnHolds.new(env, branch_hold, @cut.paths)
    end

    def build(previews)
      candidates = previews.select(&:releasable).map { CutCandidate.previewed(@github, it) }
      # git can write a version that GitHub's API can't, in a commit on the
      # branch, and says what it can't write either.
      built(candidates) unless candidates.any? { it.misplaced?(@cut.paths) } || failed?(candidates.first)
    end

    private

    def built(candidates)
      free = @holds.free(candidates)
      OwnBuild.new(@env, @github, free.empty? ? commit : @cut.of(free, candidates), @holds)
    end

    def failed?(candidate)
      # One request, whichever version it is asked for.
      !candidate || PassedJobs.new(@github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")), candidate.tag).problem
    end

    def commit = @env.fetch("GITHUB_SHA")
  end
end
