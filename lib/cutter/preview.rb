# frozen_string_literal: true

require_relative "entry_count"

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

      return step.preview("#{short} can't release as #{tag}: #{barred}.") if barred

      step.preview(release_line, commit: @commit.sha, version:, tag:)
    end

    def releasable = (tag unless @news.problem || barred)

    private

    def barred = (@barred ||= [@commit.problem(tag, @news)]).first

    def hold(step, problem)
      return step.preview("Nothing to release: #{problem}.") unless @news.unreadable

      step.preview(undecided(problem), problem:)
    end

    def undecided(problem) = "Cutter can't tell what #{short} would release as: #{problem}"

    def release_line = "#{short} would release as #{tag}: #{@project.changelog} lists #{EntryCount.new(@news.changes)}."

    def short = @commit.sha[0, 7].to_s

    def version = @news.changes.version_after(@news.previous_version)

    def tag = @project.tag_of(version)
  end
end
