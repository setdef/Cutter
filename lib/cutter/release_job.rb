# frozen_string_literal: true

require_relative "aftermath"
require_relative "prepared_story"
require_relative "release_run"
require_relative "tag_story"

module Cutter
  class ReleaseJob
    def initialize(env, github, report)
      @story = (env.tag? ? TagStory : PreparedStory).new(env, github)
      @run = ReleaseRun.new(env, github, report)
      @aftermath = Aftermath.new(env, github, report)
      @report = report
    end

    def work(checkouts)
      released = make
      status = finish(released, checkouts)
      @aftermath.go_on(@story.commit, @story.branch) if @story.goes_on?(released)
      status
    end

    private

    def make
      idle = @story.idle
      idle ? @report.nothing(idle) : @run.of(@story)
      @run.released
    end

    def finish(released, checkouts)
      @aftermath.of(released, checkouts, @story.tag_source)
      @report.settle
    end
  end
end
