# frozen_string_literal: true

require_relative "recorded_tag"
require_relative "unfinished"

module Cutter
  class LatestRelease
    def initialize(github, project, news)
      @github = github
      @project = project
      @news = news
    end

    def unfinished
      released = @news.released
      return unless released

      recorded = RecordedTag.of(@github, released, @project)
      # A changelog that Cutter can't read shows no heading, and the record
      # step could write none into it either.
      Unfinished.new(released, recorded.unfinished) unless recorded.unread? || recorded.finished?
    end
  end
end
