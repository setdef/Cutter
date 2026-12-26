# frozen_string_literal: true

require_relative "branch_failure"
require_relative "commit_tag"
require_relative "delivery"
require_relative "differing_workflows"
require_relative "git"
require_relative "github/error"
require_relative "release_inputs"
require_relative "run_branch"
require_relative "sole_release"
require_relative "tag_maker"
require_relative "tagged"
require_relative "untagged_hold"
require_relative "whole_artifact"

module Cutter
  class UntaggedRelease
    def initialize(env, github, preview, tag, branch_hold)
      @env = env
      @github = github
      @preview = preview
      @tagging = commit_tag(Tagged.new(tag, env.fetch("GITHUB_SHA")), branch_hold)
    end

    def release(step, err) = release_to(SoleRelease.new(step), err)

    def release_to(report, err, share = WholeArtifact.new(@github))
      candidate = candidate(share)
      UntaggedHold.new(@env, @github, @tagging).problem(candidate.publication) ||
        Delivery.new(@env, @github, @tagging, candidate).to(report, err)
    rescue GitHub::Error, GitFailure
      # One package's failure holds back no other.
      BranchFailure.from(@env).caught
    end

    private

    def candidate(share)
      ReleaseInputs.new(@env, @github, @preview.project, @preview.news).release(@tagging.tagged.tag, share)
    end

    def commit_tag(tagged, branch_hold)
      workflows = DifferingWorkflows.new(@github, tagged.commit, RunBranch.from(@env))
      maker = TagMaker.new(@github, tagged, workflows) { branch_hold.of_release(@preview.project, tagged.tag) }
      CommitTag.new(tagged, @preview.news, maker)
    end
  end
end
