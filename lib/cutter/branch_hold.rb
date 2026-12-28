# frozen_string_literal: true

require_relative "branch_commits"
require_relative "caller_workflow"
require_relative "hold"
require_relative "prepared"
require_relative "red_branch"

module Cutter
  class BranchHold
    # What keeps a run from making a commit on its branch.
    PENDING = "%s isn't out yet, and Cutter releases one version at a time. Once it is out, or taken back, Cutter " \
              "starts a run for what came since."

    def initialize(story)
      @story = story
      @github = story.github
    end

    def at(tip)
      recent = BranchCommits.new(@github.recent_commits(tip))
      commits = recent.standing
      again(commits) || undone(recent) || pending(commits) || red
    end

    private

    def branch = @story.branch

    def again(commits)
      made = commits.made_by(@story.run)
      Prepared.again(made, @story) if made
    end

    def undone(commits)
      taken = commits.taken_back
      # A version that is out stays out, whatever becomes of its commit.
      return if (taken - @github.tags.keys).empty?

      Hold.summary("Cutter took #{taken.join(', ')} back, and nobody has pushed since, so this run releases nothing. " \
                   "The next push to #{branch} starts it again.")
    end

    def pending(commits)
      waiting = commits.waiting(@github.tags)
      Hold.summary(format(PENDING, waiting.join(", "))) if waiting.any?
    end

    def red
      RedBranch.new(branch) if @github.verdict_on(CallerWorkflow.file(@story.env), branch) == :failed
    end
  end
end
