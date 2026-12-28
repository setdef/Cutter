# frozen_string_literal: true

require_relative "branch_commit"
require_relative "branch_story"
require_relative "missing_trunk"
require_relative "prepared_change"
require_relative "previewed_branches"
require_relative "run_commit"
require_relative "unmade_commit"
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
      return RunCommit.of_tag(@env) if @env.tag?

      MissingTrunk.new(@env, @settings.branches.trunk).hold(@github) || unreleased ||
        made(Workplace.new(checkouts.call(branch), commands.call(@settings.record_command), @date), &)
    end

    private

    def branch = @env.fetch("GITHUB_REF_NAME")

    def unreleased = (RunCommit.of_run(@env) unless PreviewedBranches.new(@settings).include?(branch))

    def made(workplace)
      change = PreparedChange.new(BranchStory.new(@env, @github), workplace)
      result = change.push
      yield(change.late)
      result == BranchCommit::PUSHED ? change.prepared : UnmadeCommit.new(branch, result).hold
    end
  end
end
