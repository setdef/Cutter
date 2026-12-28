# frozen_string_literal: true

require_relative "preview"

module Cutter
  class AwaitingPreview < Preview
    def initialize(news, project, commit, github)
      super(news, project, commit)
      @github = github
    end

    def report(step)
      # A changelog with nothing to release, or one Cutter can't read, is
      # worth saying whatever the run waits for.
      return super if news.problem || !awaited

      step.notice(waiting)
    end

    def releasable = (super unless awaited)

    private

    def awaited
      # Only the run for a person's tag releases 1.0.0, so a later commit
      # released while that run waits would take 1.0.0's entries under
      # another version. Only the latest tag before the commit counts, so one
      # from before a project used Cutter, with later tags after it, holds
      # nothing.
      (@awaited ||= [[news.previous].compact.find { it.unpublished_stable?(@github) }&.tag]).first
    end

    def waiting
      "#{awaited} has no published release, so Cutter releases nothing from #{short} until GitHub publishes " \
        "one: if the run for #{awaited} stopped, run its release job again"
    end
  end
end
