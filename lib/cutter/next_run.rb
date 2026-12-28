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

    def after(commit, branch)
      # Whoever pushed meanwhile got a run that waited for this one.
      tip = @github.branch(branch).commit.to_s
      return if ["", commit].include?(tip)

      env = @env.on(branch)
      story = BranchStory.new(env, @github)
      # Once a version that isn't out is taken back, the build cop starts the run.
      start(env, branch) if story.versions(tip).waiting.empty? && story.previews(tip).any?(&:releasable)
    end

    private

    def start(env, branch)
      @github.start_workflow(CallerWorkflow.file(env), branch)
      @report.started(PerPushWorkflow.of(env, @github).start(branch))
      @report.said("Started a run for what waits on #{branch}.")
    end
  end
end
