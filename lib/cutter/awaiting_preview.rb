# frozen_string_literal: true

require_relative "preview"

module Cutter
  class AwaitingPreview < Preview
    def initialize(news, project, commit, github)
      super(news, project, commit)
      @github = github
    end

    def idle = news.problem || !awaited ? super : waiting

    def releasable = (super unless awaited)

    private

    def awaited
      # Only the run for a person's tag releases 1.0.0, so a later commit
      # released while that run waits would take 1.0.0's entries under
      # another version. Only the latest tag before the commit counts, so one
      # from before a project used Cutter, with later tags after it, holds
      # nothing.
      (@awaited ||= [news.previous&.then { it.tag if it.unpublished_stable?(@github) }]).first
    end

    def waiting
      "#{awaited} isn't out yet, so this run releases nothing. Cutter starts a run for what waits once it is out."
    end
  end
end
