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
      checks(github, own_job_id).lazy.filter_map(&:problem).first
    end

    private

    def checks(github, own_job_id)
      tag = @tagged.tag
      commit = @tagged.commit
      # In the order of the reference's steps: a check asks GitHub only once
      # every check before it has passed.
      [github, tag, AnnotatedTag.new(github, tag), MovedTag.new(github, tag, commit),
       ReleaseBranch.new(github, tag, commit), PassedJobs.new(github, own_job_id, tag), @news,
       CalledVersion.new(tag, @news), @publication]
    end
  end
end
