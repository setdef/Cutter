# frozen_string_literal: true

require_relative "hold"
require_relative "job"
require_relative "passed_jobs"
require_relative "version_record"

module Cutter
  class JobsBeforeVersion
    def initialize(env, github)
      @env = env
      @github = github
    end

    def hold(tag)
      own = Integer(@env.fetch("CUTTER_CHECK_RUN_ID"))
      PassedJobs.new(@github, own, tag, conclusions).problem&.then { Hold.warning(it) }
    end

    private

    def conclusions
      # When the cut workflow gave the build no commit, GitHub skipped the jobs
      # that build, and they do their work in the run of the version commit.
      VersionRecord.from(@env).uncut? ? Job::GREEN : Job::PASSED
    end
  end
end
