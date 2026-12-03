# frozen_string_literal: true

require_relative "annotated_tag"
require_relative "artifact"
require_relative "called_version"
require_relative "checksums"
require_relative "moved_tag"
require_relative "page"
require_relative "passed_jobs"
require_relative "publication"
require_relative "recorded_tag"
require_relative "release_branch"
require_relative "tagged"
require_relative "unfinished"

module Cutter
  class Release
    def initialize(tagged:, title:, news:, publication:)
      @tagged = tagged
      @title = title
      @news = news
      @publication = publication
    end

    def problem(github, own_job_id)
      checks(github, own_job_id).lazy.filter_map(&:problem).first
    end

    # @dynamic tagged
    attr_reader :tagged

    def published? = @publication.published?

    def finished? = @publication.finished?

    def unproven(github, own_job_id)
      # A release from a run for a branch makes its tag, so of the checks of
      # a tag it asks only the run's.
      [PassedJobs.new(github, own_job_id, @tagged.tag), @publication].lazy.filter_map(&:problem).first
    end

    def go_on(step) = unfinished.go_on(step)

    def finish(step) = unfinished.report(step)

    def publish(github, err)
      tag = @tagged.tag
      discard_drafts(github, err)
      page = Page.new("#{@title} #{tag.version}", @news.changes.notes)
      github.publish_release(tag: tag.to_s, page:, assets: @publication.assets) do |stored|
        { Artifact::CHECKSUMS => Checksums.new(stored).to_s }
      end
    end

    private

    def unfinished = Unfinished.new(@tagged, @publication.unfinished)

    def discard_drafts(github, err)
      tag = @tagged.tag
      github.discard_drafts(tag.to_s).each do |id|
        err.puts("Cutter: deleted the draft release #{id} of #{tag}, which an earlier run left")
      end
    end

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
