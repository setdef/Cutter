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
      idle = @story.idle
      status = idle ? pass(idle) : release(checkouts)
      @aftermath.go_on(@story.commit, @story.branch) if @story.goes_on?(@run.released)
      status
    end

    private

    def pass(message)
      @report.nothing(message)
      0
    end

    def release(checkouts)
      @run.of(@story)
      @aftermath.of(@run.released, checkouts)
      @report.settle
    end
  end
end
