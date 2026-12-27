# frozen_string_literal: true

require "English"
require_relative "build_cop/trial_branch"
require_relative "github/error"
require_relative "input_settings"
require_relative "proof"
require_relative "proven_claim"
require_relative "step"

module Cutter
  class ProvenCommand
    def initialize(env, out, timer)
      # The job gives none of the release workflow's inputs, so they read as
      # their defaults, as GitHub hands a called workflow an input nobody gave.
      @env = InputSettings::DEFAULTS.merge(env)
      @step = Step.new(@env, out)
      @timer = timer
    end

    def run(github)
      verdict(github).tell(@step)
      0
    rescue GitHub::Error
      # Any doubt leaves the caller's jobs to do their work, and fails none.
      Doubt.new(commit, "Cutter can't tell, since #{$ERROR_INFO}").tell(@step)
      0
    end

    private

    def verdict(github) = trial? ? OnTrial.new(commit) : judged(github)

    def judged(github)
      shown = github.commit(commit)
      return Unclaimed.new(commit) unless shown.claimed?

      parent = shown.parent
      return Doubt.new(commit, shown.parents_problem) unless parent

      ProvenClaim.new(@env, github, parent).verdict(shown.cutter, @timer)
    end

    def trial? = @env.fetch("GITHUB_REF").start_with?("refs/heads/#{BuildCop::TrialBranch::PREFIX}")

    def commit = @env.fetch("GITHUB_SHA")
  end
end
