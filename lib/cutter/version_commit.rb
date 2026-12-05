# frozen_string_literal: true

require_relative "hold"
require_relative "passed_jobs"
require_relative "version_push"
require_relative "version_write"

module Cutter
  class VersionCommit
    def initialize(env, github, writes, checkouts)
      @env = env
      @github = github
      @writes = writes
      @push = VersionPush.new(env, github, checkouts)
    end

    def release(_step, _err)
      # Nothing is fetched or pushed while anything holds the release.
      held = @writes.lazy.filter_map { it.held(commit) }.first || unpassed
      held || @push.hold(@writes)
    end

    private

    def unpassed
      # One request, for the first version, which the message names.
      own = Integer(@env.fetch("CUTTER_CHECK_RUN_ID"))
      PassedJobs.new(@github, own, @writes.fetch(0).tag).problem&.then { Hold.warning(it) }
    end

    def commit = @env.fetch("GITHUB_SHA")
  end
end
