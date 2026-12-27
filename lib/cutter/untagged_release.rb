# frozen_string_literal: true

require_relative "branch_failure"
require_relative "delivery"
require_relative "git"
require_relative "github/error"
require_relative "sole_release"
require_relative "untagged_hold"
require_relative "whole_artifact"

module Cutter
  class UntaggedRelease
    def initialize(env, github, build, tagging)
      @env = env
      @github = github
      @build = build
      @tagging = tagging
    end

    def release(step, err) = release_to(SoleRelease.new(step), err)

    def release_to(report, err, share = WholeArtifact.new(@github))
      candidate = @build.candidate(@tagging.preview, @tagging.tagged, share)
      problem(candidate.publication) || Delivery.new(@env, @github, @tagging, candidate).to(report, err)
    rescue GitHub::Error, GitFailure
      # One package's failure holds back no other.
      BranchFailure.from(@env).caught
    end

    private

    def problem(publication)
      UntaggedHold.new(@env, @github, @tagging).problem(publication) do
        @build.problem(@tagging.tagged, @tagging.preview)
      end
    end
  end
end
