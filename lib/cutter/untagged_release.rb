# frozen_string_literal: true

require_relative "commit_tag"
require_relative "differing_workflows"
require_relative "release_inputs"
require_relative "run_branch"
require_relative "sole_release"
require_relative "tagged"
require_relative "untagged_hold"
require_relative "whole_artifact"

module Cutter
  class UntaggedRelease
    def initialize(env, github, preview, tag)
      @env = env
      @github = github
      @preview = preview
      @tagging = commit_tag(tag)
    end

    def release(step, err) = release_to(SoleRelease.new(step), err)

    def release_to(report, err, share = WholeArtifact.new(@github))
      candidate = ReleaseInputs.new(@env, @github, @preview.project, @preview.news).release(tagged.tag, share)
      held = UntaggedHold.new(@env, @github, @tagging).problem(candidate.publication)
      return held if held

      deliver(report, candidate, err)
      Hold::RELEASED
    end

    private

    def commit_tag(tag)
      commit = @env.fetch("GITHUB_SHA")
      workflows = DifferingWorkflows.new(@github, commit, RunBranch.from(@env))
      CommitTag.new(@github, Tagged.new(tag, commit), @preview.news, workflows)
    end

    def deliver(report, candidate, err)
      publication = candidate.publication
      # A rerun of a run that published the release goes on to record it.
      return report.unfinished(tagged, publication.unfinished) if publication.published?

      @tagging.make
      candidate.publish(@github, err)
      report.published(tagged)
    end

    def tagged = @tagging.tagged
  end
end
