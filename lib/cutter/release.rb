# frozen_string_literal: true

require_relative "annotated_tag"
require_relative "artifact"
require_relative "called_version"
require_relative "checksums"
require_relative "moved_tag"
require_relative "on_trunk"
require_relative "page"
require_relative "passed_jobs"
require_relative "tagged"
require_relative "unreleased_tag"

module Cutter
  class Release
    def initialize(tagged:, title:, artifact:, news:)
      @tagged = tagged
      @title = title
      @artifact = artifact
      @news = news
    end

    def problem(github, own_job_id)
      checks(github, own_job_id).lazy.filter_map(&:problem).first
    end

    def publish(github, err)
      tag = @tagged.tag
      discard_drafts(github, err)
      page = Page.new("#{@title} #{tag.version}", @news.changes.notes)
      github.publish_release(tag: tag.to_s, page:, assets: @artifact.assets) do |stored|
        { Artifact::CHECKSUMS => Checksums.new(stored).to_s }
      end
    end

    private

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
      [github, tag, AnnotatedTag.new(github, tag), MovedTag.new(github, tag, commit), OnTrunk.new(github, tag, commit),
       PassedJobs.new(github, own_job_id, tag), @news, CalledVersion.new(tag, @news), UnreleasedTag.new(github, tag),
       @artifact]
    end
  end
end
