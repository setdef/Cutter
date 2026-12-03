# frozen_string_literal: true

require_relative "commit_tag"
require_relative "differing_workflows"
require_relative "release_inputs"
require_relative "run_branch"
require_relative "tagged"
require_relative "unfinished"
require_relative "untagged_hold"

module Cutter
  class UntaggedRelease
    def initialize(env, github, preview, tag)
      @env = env
      @github = github
      @preview = preview
      @tagging = commit_tag(tag)
    end

    def release(step, err)
      candidate = ReleaseInputs.new(@env, @github, @preview.project, @preview.news).release(@tagging.tagged.tag)
      held = UntaggedHold.new(@env, @github, @tagging).problem(candidate.publication)
      return held if held

      deliver(step, candidate, err)
      Hold::RELEASED
    end

    private

    def commit_tag(tag)
      commit = @env.fetch("GITHUB_SHA")
      workflows = DifferingWorkflows.new(@github, commit, RunBranch.from(@env))
      CommitTag.new(@github, Tagged.new(tag, commit), @preview.news, workflows)
    end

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
