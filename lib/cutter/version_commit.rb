# frozen_string_literal: true

require_relative "hold"
require_relative "passed_jobs"
require_relative "run_branch"
require_relative "version_change"
require_relative "version_landing"
require_relative "version_said"
require_relative "version_token"
require_relative "version_write"

module Cutter
  class VersionCommit
    def initialize(env, github, writes, checkouts)
      @env = env
      @github = github
      @writes = writes
      @checkouts = checkouts
    end

    def release(_step, _err)
      # Nothing is fetched or pushed while anything holds the release.
      held = @writes.lazy.filter_map { it.held(commit) }.first || unpassed
      held || push(VersionToken.new(@github, RunBranch.from(@env)))
    end

    private

    def unpassed
      # One request, for the first version, which the message names.
      own = Integer(@env.fetch("CUTTER_CHECK_RUN_ID"))
      PassedJobs.new(@github, own, @writes.fetch(0).tag).problem&.then { Hold.warning(it) }
    end

    def push(token) = token.problem || tried(token, @checkouts.call(@env.fetch("GITHUB_REF_NAME")))

    def tried(token, checkout)
      result = VersionChange.new(checkout, @writes).tried(token.push)
      VersionLanding.new(@github, VersionSaid.new(@writes, @env)).hold(result, checkout, token)
    end

    def commit = @env.fetch("GITHUB_SHA")
  end
end
