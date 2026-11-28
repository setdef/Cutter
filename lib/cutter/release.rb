# frozen_string_literal: true

require "tmpdir"
require_relative "annotated_tag"
require_relative "artifact"
require_relative "checksums"
require_relative "passed_jobs"
require_relative "tag"
require_relative "unreleased_tag"

module Cutter
  class Release
    def initialize(tag:, title:, artifact:)
      @tag = tag
      @title = title
      @artifact = artifact
    end

    def problem(github, own_job_id)
      # In the order of the reference's steps: a check asks GitHub only once
      # every check before it has passed.
      [github, @tag, AnnotatedTag.new(github, @tag), PassedJobs.new(github, own_job_id, @tag),
       UnreleasedTag.new(github, @tag), @artifact].lazy.filter_map(&:problem).first
    end

    def publish(github)
      with_checksums { |assets| github.publish_release(tag: @tag.to_s, title: "#{@title} #{@tag.version}", assets:) }
    end

    private

    def with_checksums
      assets = @artifact.assets
      Dir.mktmpdir do |folder|
        checksums = File.join(folder, Artifact::CHECKSUMS)
        File.binwrite(checksums, Checksums.new(assets).to_s)
        yield assets.merge(Artifact::CHECKSUMS => checksums)
      end
    end
  end
end
