# frozen_string_literal: true

require "English"
require_relative "branch_run"
require_relative "git"
require_relative "github/error"
require_relative "issues"
require_relative "logged_step"
require_relative "tag_run"
require_relative "trigger"

module Cutter
  class ReleaseCommand
    def initialize(env, out, err, tracker)
      @env = env
      @err = err
      @step = LoggedStep.new(env, out)
      @desk = Issues.desk(env, tracker, @step)
    end

    def run(github, checkouts)
      # Nothing is asked of GitHub until the run is one Cutter looks at, and
      # nothing without a token, the settings file included.
      reason = Trigger.new(@env).refusal || github.problem
      reason ? stop(reason) : proceed(github, checkouts)
    rescue GitHub::Error, GitFailure
      stop("#{$ERROR_INFO}; run the release job again")
    end

    private

    def proceed(github, checkouts)
      # Only a run for a branch writes a version commit.
      return TagRun.new(@env, @step, @desk, @err).release(github) if @env.fetch("GITHUB_REF_TYPE") == "tag"

      BranchRun.new(@env, @step, @desk, @err).release(github, checkouts)
    end

    def stop(message)
      @step.stop(message)
      1
    end
  end
end
