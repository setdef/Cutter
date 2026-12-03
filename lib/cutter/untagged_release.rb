# frozen_string_literal: true

require_relative "commit_tag"
require_relative "no_untagged_release"
require_relative "release_inputs"
require_relative "tagged"
require_relative "unfinished"
require_relative "untagged_hold"

module Cutter
  class UntaggedRelease
    def self.of(env, github, previews)
      # One run's outputs and record step hold one release, so a run for a
      # branch releases its commit for one project alone.
      preview = previews.fetch(0)
      tag = preview.releasable if env.fetch("CUTTER_RELEASE_WITHOUT_TAG") == "true" && previews.one?
      tag ? new(env, github, preview, tag) : NoUntaggedRelease.new
    end

    def initialize(env, github, preview, tag)
      @env = env
      @github = github
      @preview = preview
      @tagging = CommitTag.new(github, Tagged.new(tag, env.fetch("GITHUB_SHA")), preview.news)
    end

    def release(step, err)
      candidate = ReleaseInputs.new(@env, @github, @preview.project, @preview.news).release(@tagging.tagged.tag)
      held = UntaggedHold.new(@env, @github, @tagging).problem(candidate.publication)
      deliver(step, candidate, err) unless held
      held
    end

    private

    def deliver(step, candidate, err)
      publication = candidate.publication
      # A rerun of a run that published the release goes on to record it.
      return Unfinished.new(tagged, publication.unfinished).report(step) if publication.published?

      @tagging.make
      candidate.publish(@github, err)
      published(step)
    end

    def tagged = @tagging.tagged

    def published(step)
      step.publish(**tagged.outputs)
      # The record step takes a run for a branch's release from these.
      step.output(tagged.handed)
    end
  end
end
