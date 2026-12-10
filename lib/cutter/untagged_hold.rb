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
      tagged = @tagging.tagged
      tag = tagged.tag
      VersionRecord.from(@env).built.problem(tag) || LaterTag.new(@tagging.news, tagged).problem ||
        @tagging.news.call.held(tag) || waiting(publication)
    end

    private

    def waiting(publication)
      return finished(publication) if publication.published?

      problem = PassedJobs.new(@github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")), @tagging.tagged.tag).problem ||
                publication.problem
      problem ? Hold.warning(problem) : @tagging.problem
    end

    def finished(publication)
      Hold.summary("GitHub has published #{@tagging.tagged.tag}, and its record is finished.") if publication.finished?
    end
  end
end
