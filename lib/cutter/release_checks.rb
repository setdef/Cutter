# frozen_string_literal: true

require_relative "annotated_tag"
require_relative "called_version"
require_relative "moved_tag"
require_relative "passed_jobs"
require_relative "release_branch"

module Cutter
  class ReleaseChecks
    def initialize(tagged, news, publication)
      @tagged = tagged
      @news = news
      @publication = publication
    end

    def problem(github, own_job_id)
      # A release that is finished has nothing left to stop, so no check
      # after these two can fail the run for it.
      github.problem || @tagged.tag.problem || (unfinished(github, own_job_id) unless @publication.finished?)
    end

    private

    def unfinished(github, own_job_id)
      tag = @tagged.tag
      commit = @tagged.commit
      branch = ReleaseBranch.new(github, tag, commit)
      # In the order of the reference's steps: a check asks GitHub only once
      # every check before it has passed.
      [AnnotatedTag.new(github, tag), MovedTag.new(github, tag, commit),
       branch, PassedJobs.new(github, own_job_id, tag), @news,
       CalledVersion.new(tag, @news, branch), @publication].lazy.filter_map(&:problem).first
    end
  end
end
