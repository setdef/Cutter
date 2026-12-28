# frozen_string_literal: true

require_relative "branch_story"
require_relative "caller_repository"
require_relative "caller_workflow"
require_relative "per_push_workflow"
require_relative "recording"
require_relative "stable_move"
require_relative "version"

module Cutter
  class Aftermath
    def initialize(env, github, report)
      @env = env
      @github = github
      @report = report
    end

    def of(released, checkouts)
      # What is left to do once a run's releases are out.
      released.map(&:stable).each { StableMove.new(it, @github, @report.of_stable(it.name)).run }
      copied(released).each { copy(it, checkouts.call(trunk)) }
    end

    def go_on(commit)
      # Whoever pushed meanwhile got a run that waited for this one.
      tip = @github.branch(branch).commit
      return if [nil, commit].include?(tip)

      start if BranchStory.new(@env, @github).previews(tip.to_s).any?(&:releasable)
    end

    private

    def start
      @github.start_workflow(CallerWorkflow.file(@env), branch)
      @report.started(PerPushWorkflow.of(@env, @github).start(branch))
      @report.said("Started a run for what waits on #{branch}.")
    end

    def branch = @env.fetch("GITHUB_REF_NAME")

    def trunk = @env.settings.branches.trunk

    def copied(released)
      # Trunk has the section of what came from trunk, 1.0.0 included.
      branch == trunk ? [] : released.map(&:news).reject { it.tagged.first_stable? }
    end

    def copy(news, checkout)
      record = news.record(CallerRepository.url(@env)) or return
      problem = Recording.new(checkout:, path: news.project.changelog, record:, log: @report.log).problem
      tag = record.tag
      problem ? @report.left(tag, problem) : @report.said("#{trunk}'s changelog has the section of #{tag}.")
    end
  end
end
