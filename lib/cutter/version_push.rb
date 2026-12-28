# frozen_string_literal: true

require_relative "branch_failure"
require_relative "holds"
require_relative "jobs_before_version"
require_relative "version_change"
require_relative "version_landing"
require_relative "version_said"
require_relative "version_token"

module Cutter
  class VersionPush
    def initialize(env, github, checkouts)
      @env = env
      @github = github
      @checkouts = checkouts
    end

    def hold(writes)
      # One request for the jobs, for the first version, which the message
      # names.
      jobs = JobsBeforeVersion.new(@env, @github)
      BranchFailure.from(@env).guarding { jobs.hold(writes.fetch(0).tag) || pushed(writes) }
    end

    private

    def pushed(writes)
      branch = @env.fetch("GITHUB_REF_NAME")
      landed(writes, @checkouts.call(branch), VersionToken.new(@github, branch))
    end

    def landed(writes, checkout, token)
      results = VersionChange.new(checkout, writes).results(token)
      Holds.new(results.flat_map { |result, group| landing(group).hold(result, checkout, token).parts })
    end

    def landing(writes) = VersionLanding.new(@github, VersionSaid.new(writes, @env))
  end
end
