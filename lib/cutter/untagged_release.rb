# frozen_string_literal: true

require_relative "branch_failure"
require_relative "covered_tag"
require_relative "delivery"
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
      # One package's failure holds back no other.
      BranchFailure.from(@env).guarding do
        candidate = @build.candidate(@tagging.preview, @tagging.tagged, share)
        requests = candidate.requests(@github.allowance)
        requests.hold || problem(candidate.publication) || delivery(candidate, requests).to(report, err)
      end
    end

    private

    def delivery(candidate, requests)
      Delivery.new(@env, @github, CoveredTag.new(@tagging, requests), candidate)
    end

    def problem(publication)
      UntaggedHold.new(@env, @github, @tagging).problem(publication) do
        @build.problem(@tagging.tagged, @tagging.preview)
      end
    end
  end
end
