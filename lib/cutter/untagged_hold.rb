# frozen_string_literal: true

require_relative "hold"
require_relative "later_tag"
require_relative "passed_jobs"
require_relative "version_record"

module Cutter
  class UntaggedHold
    def initialize(env, github, tagging)
      @env = env
      @github = github
      @tagging = tagging
    end

    def problem(publication)
      # What the run built, and what else is tagged, matter only to a release
      # it would still make.
      return finished(publication) if publication.published?

      tagged = @tagging.tagged
      LaterTag.new(@tagging.news, tagged).problem(@github) || VersionRecord.from(@env).built.problem(tagged.tag) ||
        unbuilt(tagged) || unpassed(publication)
    end

    private

    def unbuilt(tagged)
      # An earlier try left the tag on a version commit, and the files of this
      # run, built from that one's parent, may state the version before.
      return if tagged.commit == @env.fetch("GITHUB_SHA")

      short = tagged.short
      Hold.notice("#{tagged.tag} points at #{short}, which this run didn't build, so the run of #{short} releases " \
                  "it, unless that run stops, and then a later commit's run releases the changes")
    end

    def unpassed(publication)
      problem = PassedJobs.new(@github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")), @tagging.tagged.tag).problem ||
                publication.problem
      Hold.warning(problem) if problem
    end

    def finished(publication)
      Hold.summary("GitHub has published #{@tagging.tagged.tag}, and its record is finished.") if publication.finished?
    end
  end
end
