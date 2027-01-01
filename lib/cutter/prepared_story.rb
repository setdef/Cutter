# frozen_string_literal: true

require_relative "branch_story"
require_relative "last_look"
require_relative "passed_jobs"
require_relative "prepared_note"
require_relative "previewed_branches"
require_relative "release_concerns"
require_relative "version_contents"

module Cutter
  class PreparedStory
    def initialize(env, github)
      @env = env
      @github = github
      @branch = BranchStory.new(env, github)
      @note = PreparedNote.read(env.fetch("CUTTER_PREPARED")) || remade
    end

    def names = @note.tags

    def commit = @note.commit

    def idle = ("Nothing to release." if names.empty?)

    def hold(plans) = LastLook.new(@github, @branch.branch, VersionContents.new(@github, commit, plans)).hold

    def unpassed(message) = ReleaseConcerns.unpassed(@branch.branch, message)

    def branch = @branch.branch

    def tag_source = @branch

    def goes_on?(_released)
      # What waits on a branch that was red when the run began goes on once
      # this run shows it green.
      names.any? || (@note.red? && passed?)
    end

    private

    def remade
      # The note may not have reached this job, and the branch tells whether the
      # prepare job made a commit.
      made = @branch.made if PreviewedBranches.new(@env.settings).include?(@branch.branch)
      made ? made.note : PreparedNote.new({})
    end

    def passed? = !PassedJobs.of(@env, @github).problem
  end
end
