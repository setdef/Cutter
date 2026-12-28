# frozen_string_literal: true

require_relative "branch_story"
require_relative "caller_workflow"
require_relative "per_push_workflow"

module Cutter
  class NextRun
    def initialize(env, github, report)
      @env = env
      @github = github
      @report = report
    end

    def after(commit)
      # Whoever pushed meanwhile got a run that waited for this one.
      tip = @github.branch(branch).commit.to_s
      return if ["", commit].include?(tip)

      story = BranchStory.new(@env, @github)
      # Once a version that isn't out is taken back, the build cop starts the run.
      start if story.versions(tip).waiting.empty? && story.previews(tip).any?(&:releasable)
    end

    private

    def branch = @env.fetch("GITHUB_REF_NAME")

    def start
      @github.start_workflow(CallerWorkflow.file(@env), branch)
      @report.started(PerPushWorkflow.of(@env, @github).start(branch))
      @report.said("Started a run for what waits on #{branch}.")
    end
  end
end
