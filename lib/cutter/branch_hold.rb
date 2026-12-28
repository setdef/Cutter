# frozen_string_literal: true

require_relative "caller_workflow"
require_relative "hold"
require_relative "prepared"
require_relative "red_branch"
require_relative "series"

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
      versions = @story.versions(tip)
      again(versions) || undone(versions.undone) || pending(versions.waiting) || red
    end

    def again(versions)
      made = versions.made
      Prepared.again(made, @story) if made
    end

    private

    def branch = @story.branch

    def undone(taken)
      return if taken.empty?

      Hold.summary("Cutter took #{Series.new(taken)} back, and nobody has pushed since, so this run releases " \
                   "nothing. The next push to #{branch} starts it again.")
    end

    def pending(waiting)
      Hold.summary(format(PENDING, Series.new(waiting))) if waiting.any?
    end

    def red
      RedBranch.new(branch) if @github.verdict_on(CallerWorkflow.file(@story.env), branch) == :failed
    end
  end
end
