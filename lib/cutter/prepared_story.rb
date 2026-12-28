# frozen_string_literal: true

require_relative "branch_story"
require_relative "passed_jobs"
require_relative "prepared_note"

module Cutter
  class PreparedStory
    def initialize(env, github)
      @env = env
      @github = github
      @note = PreparedNote.read(env.fetch("CUTTER_PREPARED"))
    end

    def names = @note.tags

    def commit = @note.commit

    def idle = ("Nothing to release." if names.empty?)

    def hold(_plans) = BranchStory.new(@env, @github).taken_back(commit)

    def goes_on?
      # What waits on a branch that was red when the run began goes on once
      # this run shows it green.
      names.any? || (@note.red? && passed?)
    end

    private

    def passed? = !PassedJobs.new(@github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")), "").problem
  end
end
