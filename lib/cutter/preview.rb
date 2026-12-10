# frozen_string_literal: true

module Cutter
  class Preview
    def initialize(news, project, commit)
      @news = news
      @project = project
      @commit = commit
    end

    # @dynamic news, project
    attr_reader :news, :project

    def report(step)
      problem = @news.problem
      return hold(step, problem) if problem

      unread = self.unread
      return undecided(step, unread) if unread

      return step.preview("#{short} can't release as #{tag}: #{barred}.") if barred

      step.preview(release_line, commit: @commit.sha, version: version.stated, tag:)
    end

    def releasable = (tag unless @news.problem || unread || barred)

    private

    def barred = (@barred ||= [@commit.problem(tag, @news)]).first

    def unread = @news.call.unread

    def hold(step, problem)
      return step.preview("Nothing to release: #{problem}.") unless @news.unreadable

      undecided(step, problem)
    end

    def undecided(step, problem)
      step.preview("Cutter can't tell what #{short} would release as: #{problem}", problem:)
    end

    def release_line = "#{short} would release as #{tag}: #{@project.changelog} lists #{@news.described}."

    def short = @commit.sha[0, 7].to_s

    def version = @news.call.version

    def tag = @project.tag_of(version)
  end
end
