# frozen_string_literal: true

require_relative "hold"
require_relative "version_record"

module Cutter
  class LostRecord
    ARTIFACT = "cutter-version"

    def initialize(env, github)
      @env = env
      @github = github
    end

    def lost?
      # The release workflow downloads no record when its input keeps releases
      # to pushed tags. A download that fails leaves none either, so only
      # GitHub knows whether the run has one.
      @env.fetch("CUTTER_RELEASE_WITHOUT_TAG") == "true" && !VersionRecord.from(@env).exist? &&
        @github.artifact_uploaded?(ARTIFACT)
    end

    def release(_step, _err)
      # Without the record, a run that cut a commit looks like one that has to
      # write the version on the branch.
      Hold.warning("the artifact #{ARTIFACT}, which says what this run's build was given, could not be downloaded, " \
                   "so Cutter releases nothing from #{@env.fetch('GITHUB_SHA')[0, 7]}: run the release job again, or " \
                   "a later commit's run releases its changes")
    end
  end
end
