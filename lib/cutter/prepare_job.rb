# frozen_string_literal: true

require_relative "branch_commit"
require_relative "branch_story"
require_relative "hold"
require_relative "missing_trunk"
require_relative "prepared_change"
require_relative "previewed_branches"
require_relative "push_answer"
require_relative "release_concerns"
require_relative "run_commit"
require_relative "workplace"

module Cutter
  class PrepareJob
    def initialize(env, github, date)
      @env = env
      @github = github
      @date = date
      @settings = env.settings
    end

    def result(checkouts, commands, &)
      return tagged if @env.tag?

      MissingTrunk.new(@env, @settings.branches.trunk).hold(@github) || unreleased ||
        made(Workplace.new(checkouts.call(branch), commands.call(@settings.record_command), @date), &)
    end

    private

    def branch = @env.fetch("GITHUB_REF_NAME")

    def commit = @env.fetch("GITHUB_SHA")

    def tagged
      tag = @settings.packages.of_tag(branch).tag(branch)
      RunCommit.new(commit, [tag].select(&:version))
    end

    def unreleased = (RunCommit.new(commit) unless PreviewedBranches.new(@settings).include?(branch))

    def made(workplace)
      change = PreparedChange.new(BranchStory.new(@env, @github), workplace)
      result = change.push
      yield(change.late)
      result == BranchCommit::PUSHED ? change.prepared : held(result)
    end

    def held(result)
      case result
      when PushAnswer::RACED then Hold.later("#{branch} moved under every try to push to it")
      when PushAnswer::FAILED then Hold.later("git push failed")
      when String then stuck("#{result}, so Cutter releases nothing from #{branch}")
      else result
      end
    end

    def stuck(message) = Hold.new(message, :warning, concerns: [ReleaseConcerns.branch(branch, message)])
  end
end
