# frozen_string_literal: true

require_relative "branch_failure"
require_relative "commit_tag"
require_relative "delivery"
require_relative "differing_workflows"
require_relative "github/error"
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
      candidate = candidate(share)
      UntaggedHold.new(@env, @github, @tagging).problem(candidate.publication) ||
        Delivery.new(@env, @github, @tagging, candidate).to(report, err)
    rescue GitHub::Error
      # One package's failure holds back no other.
      BranchFailure.from(@env).caught
    end

    private

    def candidate(share)
      ReleaseInputs.new(@env, @github, @preview.project, @preview.news).release(@tagging.tagged.tag, share)
    end

    def commit_tag(tag)
      commit = @env.fetch("GITHUB_SHA")
      workflows = DifferingWorkflows.new(@github, commit, RunBranch.from(@env))
      CommitTag.new(@github, Tagged.new(tag, commit), @preview.news, workflows)
    end
  end
end
